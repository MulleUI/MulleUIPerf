<!-- keywords: patterns, debugger, MulleUIPerf, nanoperf, PerfGraph, GPUtimer -->
# patterns

There are no repo-local demos or tests here, so the reliable debugger patterns come straight from `src/MulleUIPerf.m` and `src/nanoperf.m`.

## Trace missing overlay issues at the window boundary

- Start by confirming the window actually owns a `MulleUIPerf` instance as its frame delegate.
- Then trace the three callbacks in order; if `didDrawFrame:` is not reached, graph code is not your first bug.
- Treat `MulleUIPerf` as a single delegate endpoint, not as a delegate chain.

```objc
MulleUIPerf   *perf;

perf = [[[MulleUIPerf alloc] init] autorelease];
[window setFrameDelegate:perf];
```

`src/MulleUIPerf.m` shows the entire live path: `willBeginFrame:` calls `setupTimers`, `didDrawFrame:` calls `drawInContext:`, and `didEndFrame:` updates the graphs.

## Debug delayed numbers by following the intended frame split

- `_dt` is captured at frame start in `setupTimers`.
- `_cpuTime` is computed in `didEndFrame:` from the current time minus the frame-start timestamp.
- `renderGraph` runs before those updates, so the overlay intentionally shows the previous frame.

If numbers seem one frame late, that is the local design, not a callback ordering bug.

## Debug each optional panel through its own gate

- The GPU panel depends on `_gpuTimer.supported`.
- The memory panel depends on both `HAVE_MEM_GRAPH` and `[perf isMemoryGraphEnabled]`.
- In `src/nanoperf.m`, the no-OpenGL build turns the GPU timer functions into stubs.

```objc
MulleUIPerf   *perf;

perf = [[[MulleUIPerf alloc] init] autorelease];
[perf setMemoryGraphEnabled:NO];
[window setFrameDelegate:perf];
```

If the memory toggle appears to do nothing, check the compile-time branch before changing the property logic.

## Use `PerfGraph` rules to explain odd graphs

- `GRAPH_HISTORY_COUNT` is fixed at `100`.
- `updateGraph` advances a ring buffer by one sample per frame.
- `renderGraph` hardcodes a `200x35` panel and clamps values to `80 FPS`, `20 ms`, or `100%` depending on style.

```c
struct PerfGraph   graph;

initGraph( &graph, GRAPH_RENDER_MS, "CPU Time");
updateGraph( &graph, cpu_time);
renderGraph( context, 5.0f, 42.0f, &graph);
```

When a graph looks flat or low, check for clamp limits or cold-start averaging before changing the measurement code.

## Debug load issues through the generated public plumbing

- `src/MulleUIPerf.h` imports `src/generic/import.h`.
- `src/nanoperf.h` exports C symbols with `MULLE_UI_PERF_GLOBAL` from `src/generic/include.h`.
- `src/MulleObjCDeps+MulleUIPerf.m` includes generated `objc-deps.inc` at build time.

If a dependent Objective-C library fails to pick up this library, inspect the public dependency header and the generated loader include path first.
