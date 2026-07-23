<!-- keywords: patterns, MulleUIPerf, nanoperf, PerfGraph, CGContext -->
# patterns

## Install the overlay at the window boundary

- Create one `MulleUIPerf` object per window you want to profile.
- Keep it alive for as long as that window uses it as its frame delegate.
- Use the window API directly; there is no chaining logic in `MulleUIPerf`.

```objc
MulleUIPerf   *perf;

perf = [[[MulleUIPerf alloc] init] autorelease];
[window setFrameDelegate:perf];
```

`src/MulleUIPerf.m` shows the intended lifecycle: timing starts in `willBeginFrame:`, the overlay is rendered in `didDrawFrame:`, and the graphs are updated after the frame in `didEndFrame:`.

## Toggle only the optional memory panel

- The public switch is `setMemoryGraphEnabled:`.
- This only controls the extra GPU-memory panel; it does not affect the frame or CPU graphs.
- In this repo the flag is meaningful only in builds where `HAVE_MEM_GRAPH` is compiled in.

```objc
MulleUIPerf   *perf;

perf = [[[MulleUIPerf alloc] init] autorelease];
[perf setMemoryGraphEnabled:NO];
[window setFrameDelegate:perf];
```

## Treat `nanoperf` as the reusable graph layer

- `initGraph` once with a style and label.
- `updateGraph` once per new sample.
- `renderGraph` with a `CGContext *` and explicit `x`/`y`; the helper draws one full panel.

```c
struct PerfGraph   graph;

initGraph( &graph, GRAPH_RENDER_MS, "CPU Time");
updateGraph( &graph, cpu_time);
renderGraph( context, 5.0f, 42.0f, &graph);
```

The local renderer in `src/nanoperf.m` hardcodes the panel size to `200x35`, so callers stack panels by moving `y` rather than by passing width/height.

## Mirror the existing frame-timing split

- Use `_dt`-style frame delta data for the FPS graph.
- Use end-of-frame elapsed time for the CPU graph.
- Keep graph updates in `didEndFrame:` so the numbers shown during `didDrawFrame:` belong to the previous frame.

That previous-frame display is deliberate in `src/MulleUIPerf.m`; it avoids rendering the overlay while simultaneously measuring the same overlay draw.

## Guard the overlay with `MULLE_UI_PERF`

- Importing `src/MulleUIPerf.h` defines the preprocessor symbol `MULLE_UI_PERF`.
- Use that define in consumer code to conditionally compile the overlay setup:

```objc
#ifdef MULLE_UI_PERF
   [window setFrameDelegate:[[[MulleUIPerf alloc] init] autorelease]];
#endif
```

- The library itself also uses compile-time gates (`HAVE_MEM_GRAPH`, `MULLE_UIPERF_NO_OPENGL`) internally; do not reuse those names in consumer code.

## Keep public exports on the generated wrappers

- Public Objective-C headers import `src/generic/import.h`.
- Public C exports use `MULLE_UI_PERF_GLOBAL` from `src/generic/include.h`.
- Dependent libraries rely on `src/MulleObjCDeps+MulleUIPerf.h` staying public.

Follow that pattern instead of pulling private headers into exported headers.
