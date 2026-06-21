<!-- keywords: quirks, pitfalls, debugger, MulleUIPerf, nanoperf, GPUtimer -->
# quirks

## The graph overlay is intentionally one frame behind

- `didDrawFrame:` renders the current panels.
- `didEndFrame:` pushes the current frame's samples into the ring buffers.

Do not treat that lag as a regression unless you also want the overlay to measure its own draw cost.

## Fresh graphs start biased low

- `initGraph` zero-fills all `100` history slots.
- `getGraphAverage` always averages all `100` slots.

The first roughly 100 frames are cold-start data, not steady-state numbers.

## The GPU panel is wired for extension work, not enabled output

- `initGPUTimer` zeroes the timer and leaves `supported` at `0`.
- `startGPUTimer` and `stopGPUTimer` return early when `supported == 0`.
- Even in the OpenGL path, `stopGPUTimer` does not yet convert query results into timings.

So "no GPU graph" is the expected local baseline.

## The memory panel is not just a property

- `setMemoryGraphEnabled:` only matters inside the `HAVE_MEM_GRAPH` branch in `src/MulleUIPerf.m`.
- That branch also assumes the NVX GPU memory constants are available.

If the setter exists but no panel appears, check the compile-time feature test before changing runtime code.

## The local renderer is `CGContext` code, not upstream NanoVG code

- `renderGraph` takes `CGContext *`.
- `src/MulleUIPerf.m` preloads the `"sans"` font before drawing.
- `src/nanoperf.m` formats and paints each panel directly with MulleCG calls.

When debugging rendering, follow the local MulleCG path instead of upstream `nanoperf` examples.

## Only one frame delegate owns the callbacks

- Setting `MulleUIPerf` on a `UIWindow` replaces any existing frame delegate.
- The class does not forward delegate methods.

If another overlay or recorder disappears after installing `MulleUIPerf`, this is the first place to look.

## Loader plumbing depends on generated files

- `src/MulleObjCDeps+MulleUIPerf.m` includes `objc-deps.inc`.
- `src/generic/import.h` and `src/generic/include.h` are the public wrapper headers, not private implementation includes.

When load or link failures look mysterious, inspect generated loader artifacts and public-header wiring before editing the profiler logic.
