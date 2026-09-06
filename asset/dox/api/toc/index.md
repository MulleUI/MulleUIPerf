# MulleUIPerf Library Documentation for AI
<!-- Keywords: performance, profiling, FPS, GPU, metrics, visualization, nanoperf -->

## 1. Introduction & Purpose

MulleUIPerf is a performance monitoring wrapper for MulleUICore applications
that provides real-time visualization of rendering performance metrics. It
wraps the **nanoperf** library in a convenient Objective-C class (`MulleUIPerf`)
that acts as a frame delegate for `UIWindow`. The library tracks and displays
frame rates (FPS), CPU time, GPU time, and optionally GPU memory usage through
on-screen graphs rendered using the `CGContext` abstraction (MulleCG). This
enables developers to identify performance bottlenecks and optimize their UI
rendering pipeline during development.

The library is designed to be minimally invasive — instantiate `MulleUIPerf`
and assign it as the `-frameDelegate` of your window. It is part of the
**MulleUI** ecosystem and depends on **MulleUICore** for UI components and
**mulle-objc-list** for Objective-C support.

## 2. Key Concepts & Design Philosophy

MulleUIPerf is built around **real-time performance graph visualization** via
the `UIWindowFrameDelegate` protocol:

- **Frame Lifecycle Tracking**: Hooks into the window's frame lifecycle
  (`willBeginFrame:`, `willDrawFrame:`, `didDrawFrame:`, `didEndFrame:`) to
  measure timing at precise points.
- **Rolling History Graphs**: Performance data is stored in circular buffers
  (`PerfGraph` structures with 100 data points) and rendered as scrolling line
  graphs for immediate visual feedback on performance trends.
- **Multi-Metric Monitoring**: Separate graphs track frame time, CPU rendering
  time, GPU query results, and GPU memory availability.
- **Optional GPU Memory Monitoring**: GPU memory graphs are conditionally
  compiled based on OpenGL extension support (`NVX_gpu_memory_info`).
- **CGContext Integration**: All graphs are rendered using the MulleCG
  `CGContext` API, the same rendering abstraction used by MulleUICore for UI
  rendering. The raw NVGcontext (NanoVG) is not exposed in the public API.
- **One-Frame Lag by Design**: Graph data is updated in `didEndFrame:` but
  rendered in `didDrawFrame:`. The displayed values reflect the *previous*
  frame, avoiding recursive measurement of the overlay's own draw cost.

The design follows the **decorator pattern** — `MulleUIPerf` wraps around a
window without modifying its behavior, adding performance visualization as a
non-intrusive layer.

## 3. Core API & Data Structures

### 3.1. `MulleUIPerf.h`

```c
#define MULLE_UI_PERF_VERSION  ((0UL << 20) | (0 << 8) | 2)
```

- **MULLE_UI_PERF_VERSION** — Library version encoded as
  `(major<<20 | minor<<8 | patch)`. Current: 0.0.2.

```c
#define MULLE_UI_PERF
```

- **MULLE_UI_PERF** — Preprocessor define for testing MulleUIPerf availability.

#### `@interface MulleUIPerf : NSObject <UIWindowFrameDelegate>`

**Purpose:** Main performance monitoring class implementing the
`UIWindowFrameDelegate` protocol.

**Key Instance Variables:**
| Variable | Type | Purpose |
|---|---|---|
| `_dt` | `mulle_relativetime_t` | Time delta between frames |
| `_prevt` | `mulle_relativetime_t` | Previous frame timestamp |
| `_cpuTime` | `mulle_relativetime_t` | CPU rendering time; sentinel value is `-1.0` |
| `_fps` | `struct PerfGraph` | Frame time / FPS graph |
| `_cpuGraph` | `struct PerfGraph` | CPU time graph |
| `_gpuGraph` | `struct PerfGraph` | GPU time graph |
| `_memGraph` | `struct PerfGraph` | GPU memory usage graph |
| `_gpuTimer` | `struct GPUtimer` | GPU timing query state |
| `_renderStartTimestamp` | `mulle_absolutetime_t` | Current frame start time |
| `_firstRenderStartTimestamp` | `mulle_absolutetime_t` | First frame timestamp |

**Lifecycle:**
- `- (instancetype) init` — Initializes all four `PerfGraph` structs (`_fps`,
  `_cpuGraph`, `_gpuGraph`, `_memGraph`). Sets `_cpuTime = -1.0` sentinel.
  Enables `_isMemoryGraphEnabled` when `HAVE_MEM_GRAPH` is defined.

**Properties:**
```objc
@property( assign, setter=setMemoryGraphEnabled:) BOOL   isMemoryGraphEnabled;
```
- Controls GPU memory graph visibility. Only meaningful in builds where
  `HAVE_MEM_GRAPH` is compiled in. Unsupported builds silently show no memory
  panel regardless of this property's value.

**UIWindowFrameDelegate Protocol Methods:**

```objc
- (void) window:(UIWindow *) window
  willBeginFrame:(struct CGFrameInfo *) info
 graphicsContext:(id <UIGraphicsContext>) context;
```
- Called before frame rendering. Invokes `-[self setupTimers]` which: on the
  first frame (when `_cpuTime == -1.0`) initializes the GPU timer and resets
  `_cpuTime` to 0.0; on every frame computes `_dt` delta and starts the GPU
  timer query.

```objc
- (void)  window:(UIWindow *) window
   willDrawFrame:(struct CGFrameInfo *) info
 graphicsContext:(id <UIGraphicsContext>) context;
```
- Called before draw phase. Implementation is empty (available as extension
  point).

```objc
- (void) window:(UIWindow *) window
   didDrawFrame:(struct CGFrameInfo *) info
 graphicsContext:(id <UIGraphicsContext>) context;
```
- Called after frame is drawn. Invokes `-[self drawInContext:]` to render all
  performance graphs using `CGContext*`.

```objc
- (void) window:(UIWindow *) window
    didEndFrame:(struct CGFrameInfo *) info
 graphicsContext:(id <UIGraphicsContext>) context;
```
- Called after frame completes. Updates all graph data: calls `updateGraph`
  for `_fps` (using `_dt`), `_cpuGraph` (using wall-clock elapsed time),
  `_gpuGraph` (GPU timer results), and `_memGraph` (GPU memory percentage).
  This is where measurement data is recorded.

**Internal Methods (from implementation):**
- `- (void) setupTimers` — Frame-start timing: computes `_dt`, starts GPU
  timer, handles first-frame sentinel initialisation.
- `- (BOOL) drawInContext:(CGContext *) context` — Renders all graphs via
  `renderGraph()`. Preloads `"sans"` font. Returns `YES`.

### 3.2. `nanoperf.h`

C-level data structures and functions for the performance monitoring system.
All public functions are decorated with `MULLE_UI_PERF_GLOBAL` for correct
symbol visibility across shared/static library boundaries.

#### `enum GraphrenderStyle`

```c
enum GraphrenderStyle {
    GRAPH_RENDER_FPS,
    GRAPH_RENDER_MS,
    GRAPH_RENDER_PERCENT,
};
```

| Value | Visualization |
|---|---|
| `GRAPH_RENDER_FPS` | Frames per second (inverts time: `1.0 / time`) |
| `GRAPH_RENDER_MS` | Milliseconds (`time * 1000`) |
| `GRAPH_RENDER_PERCENT` | Percentage (0–100%) |

#### `struct PerfGraph`

Circular buffer storing historical performance data for visualization.

```c
#define GRAPH_HISTORY_COUNT 100
struct PerfGraph {
    int style;
    char name[32];
    float values[GRAPH_HISTORY_COUNT];
    int head;
};
```

| Field | Description |
|---|---|
| `style` | Rendering style from `enum GraphrenderStyle` |
| `name[32]` | Display label for the graph (up to 31 chars + NUL) |
| `values[100]` | Circular buffer of 100 float samples |
| `head` | Current write position in the buffer |

**Lifecycle:**
```c
void initGraph(PerfGraph* fps, int style, const char* name);
```
- Zeroes struct via `memset`, sets style, copies name. Call once before use.

**Core Operations:**
```c
void updateGraph(PerfGraph* fps, float frameTime);
```
- Appends a sample to the circular buffer. O(1).

```c
void renderGraph(CGContext *context, float x, float y, PerfGraph* fps);
```
- Renders one graph panel (200×35 px) at `(x, y)` using `CGContext` API.
  Draws: semi-transparent background, line plot with area fill, graph name
  label, numeric readout (FPS/ms/%). Uses `CGContextFindFont` to resolve
  `"sans"` font. Panel size is hardcoded; stack vertically by varying `y`.

```c
float getGraphAverage(PerfGraph* fps);
```
- Computes mean of all 100 samples. O(n=100). Note: on a freshly initialized
  graph, the first ~100 samples will read lower than steady state because the
  buffer initially contains zeros.

#### `struct GPUtimer`

Manages OpenGL timer queries for GPU rendering time measurement.

```c
#define GPU_QUERY_COUNT 5
struct GPUtimer {
    int supported;
    int cur, ret;
    unsigned int queries[GPU_QUERY_COUNT];
};
```

| Field | Description |
|---|---|
| `supported` | Non-zero when GPU queries are active (currently always 0 — stubbed) |
| `cur` | Current query index, incremented each frame |
| `ret` | Next result to retrieve |
| `queries[5]` | OpenGL query object IDs |

**Lifecycle:**
```c
void initGPUTimer(GPUtimer* timer);
```
- Zeroes struct. `supported` remains 0 (infrastructure present but not wired
  to enable GPU queries).

**Core Operations:**
```c
void startGPUTimer(GPUtimer* timer);
```
- Issues `glBeginQuery(GL_TIME_ELAPSED, ...)` if `supported`. No-op otherwise.

```c
int stopGPUTimer(GPUtimer* timer, float* times, int maxTimes);
```
- Ends query, retrieves available results into `times[]`. Returns count of
  results retrieved (currently always 0 since `supported` is never enabled).

**Compilation guards:** GPU timer code is active only when both
`!defined(MULLE_UIPERF_NO_OPENGL)` and `defined(MULLE_CG_BACKEND_OPENGL)`.
Otherwise stub implementations compile to no-ops.

### 3.3. `MulleObjCDeps+MulleUIPerf.h` (generated)

Public category on `MulleObjCDeps` for mulle-objc dependency declaration:

```objc
@interface MulleObjCDeps( MulleUIPerf)
+ (struct _mulle_objc_dependency *) dependencies;
@end
```

This file must remain public so dependent libraries can properly declare their
loader dependencies. It is auto-generated by `mulle-sde reflect` and should
not be edited manually.

## 4. Performance Characteristics

| Aspect | Profile |
|---|---|
| Graph storage | ~424 bytes per `PerfGraph` (4 × int/float + 100 × float) |
| Buffer update | O(1) per sample (head pointer increment + store) |
| Average calculation | O(100) per graph, once per frame |
| Rendering overhead | ~0.1–0.3 ms CPU for 4 graph panels (GPU-accelerated `CGContext`) |
| Thread safety | **Not thread-safe.** Must be used from main rendering thread only. |
| GPU query overhead | Asynchronous; results retrieved frames later to avoid pipeline stalls |
| Memory query overhead | Lightweight synchronous OpenGL state read |

**Conditional compilation impact:** When `MULLE_UIPERF_NO_OPENGL` is defined
or `MULLE_CG_BACKEND_OPENGL` is absent, GPU timer functions compile to zero-
overhead stubs. When `HAVE_MEM_GRAPH` is not defined, memory graph code is
entirely excluded.

## 5. AI Usage Recommendations & Patterns

### Best Practices

- **Installation:** Create a `MulleUIPerf` instance per window and assign as
  frame delegate using `autorelease`:
  ```objc
  [window setFrameDelegate:[[[MulleUIPerf alloc] init] autorelease]];
  ```
- **Development only.** Conditionally compile in debug builds with
  `#ifdef MULLE_UI_PERF` or `#ifdef DEBUG`.
- **Graph interpretation:** FPS graph (higher is better, 60 FPS target), CPU
  graph (lower ms is better, <16 ms for 60 FPS), GPU graph (when supported),
  memory graph (higher % available is better).
- **Memory graph control:** Use `[perf setMemoryGraphEnabled:NO]` to suppress
  the GPU memory panel. Only meaningful with `HAVE_MEM_GRAPH`.
- **Multiple windows:** Create one `MulleUIPerf` per window to profile.
- **Public C API:** `initGraph`, `updateGraph`, `renderGraph`,
  `getGraphAverage`, `initGPUTimer`, `startGPUTimer`, and `stopGPUTimer` are
  available for direct C-level use outside the Obj-C wrapper.

### Common Pitfalls

- **One-frame lag is intentional.** Displayed numbers in `didDrawFrame:`
  reflect the previous frame, not the frame being drawn. This prevents the
  overlay from measuring its own rendering cost.
- **CPU time sentinel.** `_cpuTime` starts at `-1.0` in `init`. On the first
  frame `setupTimers` resets it to `0.0` and initializes the GPU timer. Do
  not treat `_cpuTime` as a valid measurement until after the second frame
  callback.
- **GPU timer is stubbed.** `GPUtimer.supported` is never set to non-zero.
  The `_gpuGraph` panel is initialized but will not display unless a downstream
  consumer implements the missing enable/query path.
- **Memory graph is compile-time gated.** `setMemoryGraphEnabled:` is public
  but has no effect in builds without `HAVE_MEM_GRAPH` (requires OpenGL 3.3+
  or GLES 3.0+ with `NVX_gpu_memory_info`).
- **Single frame delegate.** Setting `MulleUIPerf` replaces any existing
  delegate; no callback forwarding is implemented.
- **Cold-start averages.** `getGraphAverage` always averages all 100 slots.
  Freshly initialized graphs start with zeros, so early readings are lower
  than steady-state values.
- **No direct NVGcontext.** All rendering goes through `CGContext *`. Porting
  code from upstream nanoperf requires translating to MulleCG drawing API.
- **Don't access `_`-prefixed ivars directly.** Use public properties and
  methods.

### Idiomatic Usage

- Retain the `MulleUIPerf` instance for the window's lifetime, or until
  profiling is complete.
- Guard consumer setup code with `#ifdef MULLE_UI_PERF` rather than using
  internal compile-time gates (`HAVE_MEM_GRAPH`, `MULLE_UIPERF_NO_OPENGL`).
- For custom graph visualisation, use the C API from `nanoperf.h` directly;
  the Obj-C wrapper is specifically designed for the window overlay use case.
- Follow the frame order: measurements in `didEndFrame:` are displayed in the
  next frame's `didDrawFrame:`.

## 6. Integration Examples

### Example 1: Basic Performance Overlay

```objc
#import <MulleUIPerf/MulleUIPerf.h>

- (void) setupWindow:(UIWindow *) window
{
   MulleUIPerf   *perfMonitor;

   perfMonitor = [[[MulleUIPerf alloc] init] autorelease];
   [window setFrameDelegate:perfMonitor];
   // Graphs now render automatically each frame
}
```

### Example 2: Debug-Only with Memory Graph Disabled

```objc
#import <MulleUIPerf/MulleUIPerf.h>

- (void) applicationDidFinishLaunching:(UIApplication *) app
{
   UIWindow     *window;
   MulleUIPerf  *perfMonitor;

   window = [self mainWindow];

#ifdef DEBUG
   perfMonitor = [[[MulleUIPerf alloc] init] autorelease];
   [perfMonitor setMemoryGraphEnabled:NO];
   [window setFrameDelegate:perfMonitor];
#endif
}
```

### Example 3: Runtime Toggle

```objc
#import <MulleUIPerf/MulleUIPerf.h>

@interface MyViewController : NSObject
{
   MulleUIPerf   *_perfMonitor;
   UIWindow      *_window;
}
@end

@implementation MyViewController

- (void) togglePerformanceDisplay
{
   if( _perfMonitor)
   {
      [_window setFrameDelegate:nil];
      _perfMonitor = nil;
   }
   else
   {
      _perfMonitor = [[[MulleUIPerf alloc] init] autorelease];
      [_window setFrameDelegate:_perfMonitor];
   }
}

@end
```

### Example 4: Using the C API Directly

```c
#import "nanoperf.h"
#import <CGContext.h>

void   renderCustomOverlay( CGContext *ctx, float x, float y)
{
   static struct PerfGraph   myGraph;
   static int                initialized;

   if( ! initialized)
   {
      initGraph( &myGraph, GRAPH_RENDER_MS, "My Metric");
      initialized = 1;
   }

   updateGraph( &myGraph, someMeasuredValue);
   renderGraph( ctx, x, y, &myGraph);
}
```

### Example 5: Graph Panel Layout

```c
/*
   Visual Layout (each panel is hardcoded 200×35 px at x=5):

   +------------------------------------------+
   |  Frame Time           XX.XX FPS         |  y=5
   |  [scrolling line graph] XX.XX ms        |
   +------------------------------------------+
   |  CPU Time             XX.XX ms          |  y=42 (5 + 35 + 2)
   |  [scrolling line graph]                 |
   +------------------------------------------+
   |  GPU Time             XX.XX ms          |  y=79 (if GPU timer supported)
   |  [scrolling line graph]                 |
   +------------------------------------------+
   |  GPU Memory           XX.X  %           |  y=116 (if memory enabled)
   |  [scrolling line graph]                 |
   +------------------------------------------+

   Stacking rule: next_y = current_y + 35 + 2

   Interpretation:
   - Frame Time:  target < 16.67 ms for 60 FPS (shown as FPS + ms)
   - CPU Time:    time spent in rendering code (lower is better)
   - GPU Time:    time GPU spends executing commands (lower is better)
   - GPU Memory:  available GPU memory as percentage (higher is better)
*/
```

## 7. Dependencies

Direct `mulle-sde` library dependencies (from `.mulle/etc/sourcetree/config`):

- **MulleUICore** — Provides UI framework: `UIWindow`, `UIWindowFrameDelegate`
  protocol, `CGContext`, and `CGFrameInfo` structures.
- **mulle-objc-list** — Objective-C runtime support (marked
  `no-all-load,no-bequeath,no-cmake-inherit,no-header,no-link,no-singlephase`;
  builds the loader category only, no headers linked into consumer code).

Transitive dependencies visible in the public API:

- **mulle-c11** — Provides `MULLE_C_GLOBAL` / `MULLE_C_EXTERN_GLOBAL` /
  `MULLE_C_GLOBAL_VAR` macros for symbol visibility (via `MULLE_UI_PERF_GLOBAL`).
- **mulle-time** — Provides timing types (`mulle_absolutetime_t`,
  `mulle_relativetime_t`) and `mulle_absolutetime_now()`.
- **MulleCG** — Provides the `CGContext` API for vector graphics rendering.
  The library no longer exposes or requires `NVGcontext` (NanoVG).

Conditional platform dependencies:

- OpenGL 3.3+ or `GL_ARB_timer_query` — GPU timing queries
- OpenGL ES 3.0+ — GPU timing on mobile
- `GL_NVX_gpu_memory_info` — GPU memory monitoring
