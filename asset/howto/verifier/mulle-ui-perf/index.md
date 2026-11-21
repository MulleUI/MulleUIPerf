<!-- keywords: perf overlay, frame delegate, PerfGraph, GPUtimer, memory graph, loader plumbing -->
# verifier mulle-ui-perf

Use this topic when a consumer app needs to verify that the perf overlay is wired correctly, that the displayed numbers are interpretable, or that missing GPU or memory panels are expected from local gates instead of a regression.

## Understand first

```bash
mulle-sde api apropos UIWindowFrameDelegate
mulle-sde code search "setFrameDelegate:"
mulle-sde code search "willBeginFrame:"
mulle-sde code search "didEndFrame:"
mulle-sde code search "MULLE_UI_PERF"
```

## Local references

- `README.md`
- `asset/dox/api/toc/index.md`
- `src/MulleUIPerf.h`
- `src/MulleUIPerf.m`
- `src/nanoperf.h`
- `src/nanoperf.m`
- `src/MulleObjCDeps+MulleUIPerf.h`
- `src/MulleObjCDeps+MulleUIPerf.m`
- `src/generic/import.h`
- `src/generic/include.h`

There are no repo-local `demo/` or `test/` fixtures here, so verifier guidance comes from the public headers, `asset/dox/api/toc/index.md`, and the two implementations.

## Main local surfaces

| Scenario | Start with | Local rule |
| --- | --- | --- |
| Overlay never appears | `MulleUIPerf`, `UIWindowFrameDelegate`, `src/MulleUIPerf.m` | The monitor only works as the window's frame delegate, and it does not forward another delegate. |
| FPS or CPU numbers look wrong | `didDrawFrame:`, `didEndFrame:`, `PerfGraph`, `src/nanoperf.m` | The overlay paints previous-frame samples, and averages are over a fixed 100-slot ring buffer that starts zero-filled. |
| GPU or memory panels never show | `GPUtimer`, `isMemoryGraphEnabled`, `HAVE_MEM_GRAPH`, `src/nanoperf.m` | GPU timing is disabled unless `_gpuTimer.supported` is actually enabled; the memory panel also needs compile-time OpenGL feature support, not just the property. |
| Consumer build or load fails | `MULLE_UI_PERF`, `src/MulleObjCDeps+MulleUIPerf.h`, `src/generic/import.h`, `src/generic/include.h` | Importing `src/MulleUIPerf.h` defines `MULLE_UI_PERF`; dependent libraries also need the public ObjC dependency header and generated wrapper headers intact. |

## Primary local workflow

1. Verify integration first: import `src/MulleUIPerf.h`, check that `MULLE_UI_PERF` is visible to the consuming code, create one `MulleUIPerf` instance, and attach it as the window frame delegate.
2. If the overlay draws but the numbers look suspicious, trace the frame split in `src/MulleUIPerf.m`: `willBeginFrame:` captures timing state, `didDrawFrame:` paints the panels, and `didEndFrame:` updates the graphs. One-frame lag and low early averages are the local baseline.
3. If a panel is absent, separate runtime gates from compile-time gates before changing user code: `_gpuTimer.supported` controls the GPU panel, `_isMemoryGraphEnabled` only matters inside `HAVE_MEM_GRAPH`, and `src/nanoperf.m` turns GPU timer calls into stubs when `MULLE_UIPERF_NO_OPENGL` is set or `MULLE_CG_BACKEND_OPENGL` is not present.
4. The repo adds no library-specific `MULLE_*_TRACE` environment variables, log channels, or debug-only helper APIs beyond the overlay itself. Use the shared mulle-sde debug howto for generic build flags or sanitizers.

## Verify and report

- Report whether the problem was delegate wiring, graph interpretation, compile-time gating, or dependency/header plumbing.
- Call out any result that depended on `HAVE_MEM_GRAPH`, `MULLE_UIPERF_NO_OPENGL`, or missing OpenGL support.
- Because there are no local demos or tests, cite the exact source path that established the behavior you relied on.
