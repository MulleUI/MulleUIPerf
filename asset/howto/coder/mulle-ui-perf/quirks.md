<!-- keywords: quirks, pitfalls, MulleUIPerf, nanoperf, GPUtimer -->
# quirks

## `MulleUIPerf` is the only frame delegate

- Setting it on a `UIWindow` replaces any existing frame delegate.
- The class does not forward delegate callbacks, so adding perf on top of another delegate needs an explicit wrapper object elsewhere.

## The displayed numbers lag by one frame on purpose

- `didDrawFrame:` renders the current panels.
- `didEndFrame:` updates the ring buffers.
- So the overlay shows the previous frame's samples, not the frame currently being drawn.

Do not "fix" this unless you also want to measure the overlay's own draw cost.

## GPU timing is wired for extension, not for real data yet

- `src/nanoperf.m` zeros `GPUtimer` in `initGPUTimer` and never turns `supported` on.
- `startGPUTimer` and `stopGPUTimer` early-return when `supported == 0`.
- `MulleUIPerf` therefore initializes and updates `_gpuGraph`, but the GPU panel stays hidden unless you implement the missing enable/query path too.

## The memory graph is compile-time gated

- `setMemoryGraphEnabled:` exists publicly, but `src/MulleUIPerf.m` only renders or updates the panel under `HAVE_MEM_GRAPH`.
- Unsupported builds silently behave as "no memory panel", even if callers set the property.
- The implementation also assumes `GL_NVX_gpu_memory_info` constants when that branch is active.

## `PerfGraph` startup averages are intentionally cold

- `getGraphAverage` always averages all `GRAPH_HISTORY_COUNT` slots.
- Freshly initialized graphs start full of zeroes, so the first roughly 100 samples read lower than the steady-state numbers.

If you change averaging semantics, update both the graph labels and any docs that describe the numbers.

## `_cpuTime` starts at -1.0 to suppress the first frame measurement

- `init` in `src/MulleUIPerf.m:39` sets `_cpuTime = -1.0`.
- `setupTimers` at line 53 checks that sentinel: on the first call it resets `_cpuTime` to 0.0, fires `initGPUTimer`, and captures the initial frame timestamp.
- Stop treating `_cpuTime` as a valid measurement until after the second frame callback.

## The local renderer is `CGContext`-based

- `renderGraph` takes `CGContext *`, not `NVGcontext *`.
- `src/MulleUIPerf.m` preloads `"sans"` before drawing, and `src/nanoperf.m` resolves that font with `CGContextFindFont`.
- If you port code from upstream `nanoperf`, translate it to the local MulleCG drawing API instead of pasting NanoVG calls verbatim.

## Keep the generated public-header plumbing intact

- `src/generic/import.h` is for public Objective-C headers.
- `src/generic/include.h` is for public C headers.
- `src/MulleObjCDeps+MulleUIPerf.h` must remain public so dependent libraries can declare loader dependencies correctly.
