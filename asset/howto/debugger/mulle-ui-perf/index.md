<!-- keywords: debugger, MulleUIPerf, nanoperf, PerfGraph, GPUtimer, UIWindowFrameDelegate -->
# debugger mulle-ui-perf

Use this topic when the perf overlay is missing, the numbers look wrong, the GPU or memory panels do not show up, or the library fails to load into a dependent Objective-C build.

## Understand first

```bash
mulle-sde api apropos UIWindowFrameDelegate
mulle-sde api apropos CGContext
mulle-sde code search "willBeginFrame:"
mulle-sde code search "didEndFrame:"
mulle-sde code search GPUtimer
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

There are no repo-local `demo/` or `test/` fixtures here, so debugger guidance comes from the public headers, `asset/dox/api/toc/index.md`, and the two implementations.

## Main local surfaces

| Scenario | Start with | Local rule |
| --- | --- | --- |
| Overlay never appears | `MulleUIPerf`, `UIWindowFrameDelegate`, `src/MulleUIPerf.m` | The object only draws as the window's frame delegate, and it does not forward another delegate. |
| Numbers look delayed or low | `didDrawFrame:`, `didEndFrame:`, `PerfGraph` | The overlay renders previous-frame samples, and averages are over a 100-slot ring buffer that starts full of zeroes. |
| GPU or memory panels never show | `GPUtimer`, `HAVE_MEM_GRAPH`, `src/nanoperf.m` | GPU timing stays off unless `GPUtimer.supported` is implemented and enabled; the memory panel is compile-time gated. |
| Load or export problem in a dependent library | `src/MulleObjCDeps+MulleUIPerf.h`, `src/generic/import.h`, `src/generic/include.h` | Keep the dependency header public and keep exported headers on the generated import/include wrappers. |

## Primary local workflow

1. Start at `src/MulleUIPerf.m` and trace the frame order: `willBeginFrame:` sets up timing, `didDrawFrame:` paints the overlay, `didEndFrame:` commits samples.
2. If the issue is about graph values or graph layout, switch to `src/nanoperf.m`; that file owns the ring buffer, clamps, text formatting, and the fixed `200x35` panel geometry.
3. If the issue is about a missing optional panel, separate runtime gates from compile-time gates before changing code: `_gpuTimer.supported`, `HAVE_MEM_GRAPH`, `MULLE_UIPERF_NO_OPENGL`, and `MULLE_CG_BACKEND_OPENGL` each remove output in different ways.
4. If the issue is about integration rather than rendering, inspect `src/MulleObjCDeps+MulleUIPerf.m` and the generated wrapper headers before blaming the graph code.

## Verify and report

- Report whether the failure was delegate wiring, graph semantics, compile-time gating, or loader plumbing.
- Call out any behavior that depends on `HAVE_MEM_GRAPH`, `MULLE_UIPERF_NO_OPENGL`, or `MULLE_CG_BACKEND_OPENGL`.
- Because there are no local demos or tests, cite the exact source path that established the behavior you relied on.
