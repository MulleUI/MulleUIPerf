# MulleUIPerf Library Documentation for AI
<!-- Keywords: performance, profiling, FPS, GPU, metrics, visualization, nanoperf -->

## 1. Introduction & Purpose

MulleUIPerf is a performance monitoring wrapper for MulleUICore applications that provides real-time visualization of rendering performance metrics. It wraps the **nanoperf** library in a convenient Objective-C class (`MulleUIPerf`) that acts as a frame delegate for `UIWindow`. The library tracks and displays frame rates (FPS), CPU time, GPU time, and optionally GPU memory usage through on-screen graphs rendered using the `CGContext` abstraction (MulleCG). This enables developers to identify performance bottlenecks and optimize their UI rendering pipeline during development.

The library is designed to be minimally invasive—you simply instantiate `MulleUIPerf` and assign it as the `-frameDelegate` of your window. It is part of the **MulleUI** ecosystem and depends on **MulleUICore** for UI components and **mulle-objc-list** for Objective-C support.

## 2. Key Concepts & Design Philosophy

MulleUIPerf is built around the concept of **real-time performance graph visualization**. It collects timing data at each stage of the rendering pipeline through the `UIWindowFrameDelegate` protocol:

- **Frame Lifecycle Tracking**: The library hooks into the window's frame lifecycle (`willBeginFrame`, `willDrawFrame`, `didDrawFrame`, `didEndFrame`) to measure timing at precise points.
- **Rolling History Graphs**: Performance data is stored in circular buffers (`PerfGraph` structures with 100 data points) and rendered as scrolling line graphs, providing immediate visual feedback on performance trends.
- **Multi-Metric Monitoring**: Separate graphs track different performance aspects—overall frame time, CPU rendering time, GPU query results, and GPU memory availability.
- **Optional GPU Memory Monitoring**: GPU memory graphs are conditionally compiled based on OpenGL extension support (NVX_gpu_memory_info).
- **CGContext Integration**: All graphs are rendered using the MulleCG `CGContext` API, the same rendering abstraction used by MulleUICore for UI rendering. The raw NVGcontext (NanoVG) is no longer exposed in the public API.

The design follows the **decorator pattern**—`MulleUIPerf` wraps around a window without modifying its behavior, adding performance visualization as a non-intrusive layer.

## 3. Core API & Data Structures

### 3.1. `MulleUIPerf.h`

#### `@interface MulleUIPerf : NSObject <UIWindowFrameDelegate>`

**Purpose:** Main performance monitoring class that collects and displays rendering performance metrics.

**Key Instance Variables:**
- `mulle_relativetime_t _dt` - Time delta between frames
- `mulle_relativetime_t _prevt` - Previous frame timestamp
- `mulle_relativetime_t _cpuTime` - CPU rendering time for the current frame
- `struct PerfGraph _fps` - FPS graph data structure (frame time)
- `struct PerfGraph _cpuGraph` - CPU time graph data structure
- `struct PerfGraph _gpuGraph` - GPU time graph data structure
- `struct PerfGraph _memGraph` - GPU memory usage graph data structure
- `struct GPUtimer _gpuTimer` - GPU timing query manager
- `mulle_absolutetime_t _renderStartTimestamp` - Current frame start time
- `mulle_absolutetime_t _firstRenderStartTimestamp` - First frame timestamp (for total elapsed time)

**Lifecycle Functions:**
- `- (instancetype) init` - Initializes all performance graphs and timers. Calls `initGraph` for `_fps`, `_cpuGraph`, `_gpuGraph`, and `_memGraph` (latter only when `HAVE_MEM_GRAPH` is defined). Sets `_cpuTime` to -1.0 to indicate uninitialized state. Enables `_isMemoryGraphEnabled` when GPU memory info is available.

**Properties:**
- `@property( assign, setter=setMemoryGraphEnabled:) BOOL isMemoryGraphEnabled` - Controls whether GPU memory graph is displayed (only available on platforms with appropriate OpenGL extensions).

**UIWindowFrameDelegate Protocol Methods:**
- `- (void) window:(UIWindow *) window willBeginFrame:(struct CGFrameInfo *) info graphicsContext:(id <UIGraphicsContext>) context` - Called before frame rendering begins. Calls `-[self setupTimers]`.
- `- (void) window:(UIWindow *) window willDrawFrame:(struct CGFrameInfo *) info graphicsContext:(id <UIGraphicsContext>) context` - Called before the frame draw phase (currently unused but available for future hooks).
- `- (void) window:(UIWindow *) window didDrawFrame:(struct CGFrameInfo *) info graphicsContext:(id <UIGraphicsContext>) context` - Called after the frame is drawn. Calls `-[self drawInContext:]` to render performance graphs.
- `- (void) window:(UIWindow *) window didEndFrame:(struct CGFrameInfo *) info graphicsContext:(id <UIGraphicsContext>) context` - Called after frame completes. Updates all graph data structures with current frame measurements (FPS, CPU time, GPU memory, GPU timer queries).

**Private Methods (from implementation):**
- `- (void) setupTimers` - Initializes timing infrastructure on first frame, calculates frame delta, and starts GPU timer.
- `- (BOOL) drawInContext:(CGContext *) context` - Renders all performance graphs via `renderGraph()` using the `CGContext` API.

### 3.2. `nanoperf.h`

This header defines the C-level data structures and functions that underpin the performance monitoring system. **All public functions are decorated with `MULLE_UI_PERF_GLOBAL`** for correct symbol visibility across shared/static library boundaries.

#### `enum GraphrenderStyle`

**Purpose:** Defines how performance data should be visualized in graphs.

**Values:**
- `GRAPH_RENDER_FPS` - Renders data as frames per second (inverts time values, 1.0 / time)
- `GRAPH_RENDER_MS` - Renders data as milliseconds (time * 1000)
- `GRAPH_RENDER_PERCENT` - Renders data as percentage values (0-100%)

#### `struct PerfGraph`

**Purpose:** Circular buffer that stores historical performance data for visualization.

**Key Fields:**
- `int style` - Rendering style (from `GraphrenderStyle` enum)
- `char name[32]` - Display name for the graph
- `float values[GRAPH_HISTORY_COUNT]` - Circular buffer of 100 performance samples
- `int head` - Current write position in the circular buffer

**Lifecycle Functions:**
- `void initGraph(PerfGraph* fps, int style, const char* name)` - Initializes a graph with the specified rendering style and display name. Zeroes out the struct via `memset` and copies the name.

**Core Operations:**
- `void updateGraph(PerfGraph* fps, float frameTime)` - Adds a new data point to the graph's circular buffer and advances the head pointer. O(1).
- `void renderGraph(CGContext *context, float x, float y, PerfGraph* fps)` - Renders the graph at the specified screen position using the MulleCG `CGContext` API. Draws a 200×35 pixel graph with background, line plot, font rendering, and text labels. Uses `CGContextBeginPath`, `CGContextMoveTo`, `CGContextLineTo`, `CGContextFill`, `CGContextFillColor`, `CGContextFontSize`, `CGContextCombinedTextAlignment`, `CGContextText`, `CGContextTextColor`, and `CGContextTextBackgroundColor`.
- `float getGraphAverage(PerfGraph* fps)` - Calculates the average of all 100 samples in the history buffer.

#### `struct GPUtimer`

**Purpose:** Manages OpenGL timer queries to measure GPU rendering time.

**Key Fields:**
- `int supported` - Boolean flag indicating if GPU timing queries are supported
- `int cur` - Current query index (incremented each frame)
- `int ret` - Index of the next query result to retrieve
- `unsigned int queries[GPU_QUERY_COUNT]` - Array of 5 OpenGL query objects

**Lifecycle Functions:**
- `void initGPUTimer(GPUtimer* timer)` - Initializes the GPU timer structure. Currently, the `supported` flag remains 0 (disabled) as GPU query support code is never enabled. Falls back to a no-op memset stub when OpenGL is unavailable.

**Core Operations:**
- `void startGPUTimer(GPUtimer* timer)` - Begins a GPU timing query (if supported). Issues `glBeginQuery(GL_TIME_ELAPSED, ...)` to start measuring GPU time. Falls back to a no-op when OpenGL is unavailable.
- `int stopGPUTimer(GPUtimer* timer, float* times, int maxTimes)` - Ends the GPU timing query and retrieves available results. Returns the number of timing results retrieved (currently always 0 due to disabled support). Falls back to returning 0 when OpenGL is unavailable.

**Compilation Guards:** The GPU timer implementation is guarded by `#if !defined( MULLE_UIPERF_NO_OPENGL) && defined( MULLE_CG_BACKEND_OPENGL)`. When either guard triggers, stub implementations are provided that perform no OpenGL calls.

## 4. Performance Characteristics

- **Graph Storage**: Each `PerfGraph` maintains 100 samples, consuming minimal memory (~424 bytes per graph).
- **Rendering Overhead**: Graph rendering uses the `CGContext` API which is backed by GPU-accelerated rendering. The overhead is negligible (typically <0.1ms) as it draws 4-5 simple graphs with text labels.
- **Circular Buffer Updates**: O(1) time complexity for adding new data points—just increments the head pointer modulo 100.
- **Average Calculation**: O(100) for computing the displayed average, but this occurs only once per frame per graph.
- **Thread Safety**: **Not thread-safe**. `MulleUIPerf` must be used only from the main rendering thread. All frame delegate methods are called synchronously during the rendering pipeline.
- **GPU Query Overhead**: When enabled, GPU timer queries have minimal overhead as they are asynchronous—results are retrieved several frames later to avoid pipeline stalls.
- **Memory Monitoring**: GPU memory queries (when available) use OpenGL state queries which are lightweight synchronous calls.
- **OpenGL Conditional Compilation**: When `MULLE_UIPERF_NO_OPENGL` is defined or `MULLE_CG_BACKEND_OPENGL` is not defined, GPU timer functions compile to no-op stubs with zero overhead.

**Typical Performance Impact:** Adding MulleUIPerf to a window adds approximately 0.1-0.3ms of CPU overhead per frame for graph rendering and updates, which is acceptable for development/debugging builds but should be disabled in production.

## 5. AI Usage Recommendations & Patterns

### Best Practices

- **Installation**: Simply create an instance of `MulleUIPerf` and assign it as the frame delegate: `[window setFrameDelegate:[[MulleUIPerf alloc] init]]`.
- **Automatic Lifecycle**: The object manages all timers and graphs internally. No manual setup beyond instantiation is required.
- **Development Only**: This class is intended for debugging and profiling during development. It should typically be conditionally compiled or instantiated only in debug builds.
- **Graph Interpretation**:
  - FPS graph shows frame rate (higher is better, target is 60 FPS)
  - CPU graph shows CPU rendering time in milliseconds (lower is better, target <16ms for 60 FPS)
  - GPU graph shows GPU execution time (when supported)
  - Memory graph shows GPU memory availability as a percentage (higher is better)
- **Memory Graph Control**: Use the `isMemoryGraphEnabled` property to toggle GPU memory display if it creates visual clutter or if the information is not needed.
- **Public C API**: The `initGraph`, `updateGraph`, `renderGraph`, `getGraphAverage`, `initGPUTimer`, `startGPUTimer`, and `stopGPUTimer` functions in `nanoperf.h` are all public and available for direct C-level usage.

### Common Pitfalls

- **Don't Measure MulleUIPerf Itself**: The graphs show the performance of the previous frame, not including the current graph rendering. This prevents recursive measurement issues.
- **GPU Timing Limitations**: GPU timer functionality is partially disabled in the current implementation. The infrastructure is present but result retrieval is not implemented, so GPU time graphs may not display meaningful data.
- **Platform Dependencies**: GPU memory monitoring requires OpenGL 3.3+ or OpenGL ES 3.0+ with NVX_gpu_memory_info extension. Check the `isMemoryGraphEnabled` property to determine if it's available.
- **Frame Delegate Ownership**: Only one frame delegate can be active per window. Setting `MulleUIPerf` as the frame delegate will replace any existing delegate.
- **Don't Access Internal Fields**: The instance variables prefixed with `_` are private. Use the public properties and methods instead.
- **No Direct NanoVG Access**: The API no longer exposes or requires `NVGcontext*`. All rendering goes through the `CGContext*` abstraction.

### Idiomatic Usage

- **Integration Pattern**: Create and retain the `MulleUIPerf` instance for the lifetime of the window, or until profiling is complete.
- **Conditional Compilation**: Use preprocessor macros to include MulleUIPerf only in debug builds:
  ```objc
  #ifdef DEBUG
     [window setFrameDelegate:[[MulleUIPerf alloc] init]];
  #endif
  ```
- **Non-Intrusive**: MulleUIPerf implements the delegate protocol without requiring modifications to existing rendering code.

## 6. Integration Examples

### Example 1: Basic Performance Monitoring Setup

```c
#import <MulleUIPerf/MulleUIPerf.h>

- (void) setupWindow:(UIWindow *) window
{
   MulleUIPerf   *perfMonitor;

   perfMonitor = [[MulleUIPerf alloc] init];
   [window setFrameDelegate:perfMonitor];

   // Performance graphs now render automatically each frame
}
```

### Example 2: Conditional Performance Monitoring with Memory Graph

```c
#import <MulleUIPerf/MulleUIPerf.h>

- (void) applicationDidFinishLaunching:(UIApplication *) app
{
   UIWindow        *window;
   MulleUIPerf     *perfMonitor;

   window = [self mainWindow];

#ifdef DEBUG
   perfMonitor = [[MulleUIPerf alloc] init];
   [perfMonitor setMemoryGraphEnabled:YES];
   [window setFrameDelegate:perfMonitor];
#endif
}
```

### Example 3: Toggling Performance Display at Runtime

```c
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
      _perfMonitor = [[MulleUIPerf alloc] init];
      [_window setFrameDelegate:_perfMonitor];
   }
}

@end
```

### Example 4: Understanding the Graph Display

```c
/*
   Visual Layout of Performance Graphs:
   
   +------------------------------------------+
   |  Frame Time           XX.XX FPS         | <- 5px from top
   |  [scrolling line graph] XX.XX ms        |
   +------------------------------------------+
   |  CPU Time             XX.XX ms          | <- 37px from previous
   |  [scrolling line graph]                 |
   +------------------------------------------+
   |  GPU Time             XX.XX ms          | <- If GPU timer supported
   |  [scrolling line graph]                 |
   +------------------------------------------+
   |  GPU Memory           XX.X %            | <- If memory graph enabled
   |  [scrolling line graph]                 |
   +------------------------------------------+
   
   Each graph is 200×35 pixels, positioned at x=5
   Graphs scroll from left to right, showing 100 data points
   
   Interpretation:
   - Frame Time: Target < 16.67ms for 60 FPS
   - CPU Time: Time spent in rendering code (lower is better)
   - GPU Time: Time GPU spends executing commands (lower is better)
   - GPU Memory: Available GPU memory as % (higher is better)
*/
```

### Example 5: Direct C API Usage

```c
#import "nanoperf.h"
#import <CGContext.h>

void   renderPerformanceOverlay( CGContext *ctx, float x, float y)
{
   static struct PerfGraph   myGraph;

   static int   initialized;
   if( ! initialized)
   {
      initGraph( &myGraph, GRAPH_RENDER_MS, "My Metric");
      initialized = 1;
   }

   updateGraph( &myGraph, someMeasuredValue);
   renderGraph( ctx, x, y, &myGraph);
}
```

## 7. Dependencies

MulleUIPerf has the following direct mulle-sde library dependencies:

- **MulleUICore** - Provides the UI framework including `UIWindow`, `UIWindowFrameDelegate` protocol, `CGContext`, and `CGFrameInfo` structures. Replaced the former `MulleUI` dependency.
- **mulle-objc-list** - Provides Objective-C runtime support (marked as no-link/no-header, indicating it's a build-time dependency only).

Additionally, MulleUIPerf depends on components from the MulleUI ecosystem:

- **MulleCG** - Provides the `CGContext` API for vector graphics rendering (no longer exposes NVGcontext/NanoVG in the public API)
- **mulle-c11** - Provides the `MULLE_C_GLOBAL` / `MULLE_C_EXTERN_GLOBAL` / `MULLE_C_GLOBAL_VAR` macros used for symbol visibility
- **mulle-time** - Provides timing types (`mulle_absolutetime_t`, `mulle_relativetime_t`) and functions (`mulle_absolutetime_now()`)

The library also conditionally uses OpenGL extensions when available:
- OpenGL 3.3+ or `GL_ARB_timer_query` extension (for GPU timing)
- OpenGL ES 3.0+ (for GPU timing on mobile)
- `GL_NVX_gpu_memory_info` extension (for GPU memory monitoring)
