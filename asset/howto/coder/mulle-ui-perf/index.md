<!-- keywords: MulleUIPerf, nanoperf, UIWindowFrameDelegate, PerfGraph, GPUtimer -->
# coder mulle-ui-perf

Use this topic when you touch the library's two public coding surfaces: the Objective-C window overlay in `MulleUIPerf` and the lower-level `nanoperf` graph helpers it wraps.

## Understand first

```bash
mulle-sde api cat MulleUIPerf
mulle-sde api cat PerfGraph
mulle-sde api cat GPUtimer
mulle-sde api apropos UIWindowFrameDelegate
mulle-sde code search "initGraph("
```

## Local references

- `README.md`
- `asset/dox/api/toc/index.md`
- `src/MulleUIPerf.h`
- `src/MulleUIPerf.m`
- `src/nanoperf.h`
- `src/nanoperf.m`
- `src/MulleObjCDeps+MulleUIPerf.h`
- `src/generic/import.h`
- `src/generic/include.h`

There are no repo-local `demo/` or `test/` fixtures, so concrete rules come from `src/MulleUIPerf.h`, `src/MulleUIPerf.m`, `src/nanoperf.h`, `src/nanoperf.m`, and `asset/dox/api/toc/index.md`.

## Main local surfaces

| Scenario | Start with | Local rule |
| --- | --- | --- |
| Attach the perf overlay to a window | `MulleUIPerf`, `UIWindowFrameDelegate`, `src/MulleUIPerf.m` | `MulleUIPerf` is the frame delegate; it draws in `didDrawFrame:` and records samples in `didEndFrame:`. |
| Change graph math or graph drawing | `PerfGraph`, `GPUtimer`, `src/nanoperf.h`, `src/nanoperf.m` | Graph history is a fixed 100-sample ring buffer; drawing is local `CGContext` code, not raw NanoVG API. |
| Change public export / dependency plumbing | `src/MulleObjCDeps+MulleUIPerf.h`, `src/generic/import.h`, `src/generic/include.h` | Keep the loader dependency header public and keep public headers on the generated import/include wrappers. |

## Primary local workflow

1. Decide whether the change belongs in the window-level wrapper (`MulleUIPerf`) or in the reusable C helpers (`nanoperf`).
2. Trace the frame order in `src/MulleUIPerf.m`: setup in `willBeginFrame:`, overlay draw in `didDrawFrame:`, sample updates in `didEndFrame:`.
3. If you change graph semantics, check the matching clamp/average/render behavior in `src/nanoperf.m`; the wrapper assumes the existing 200x35 stacked panels and 100-sample history.

## Verify and report

- Report whether you changed wrapper behavior, `nanoperf` behavior, or both.
- Call out any change that affects compile-time branches such as `HAVE_MEM_GRAPH` or `MULLE_UIPERF_NO_OPENGL`.
- Because there are no local demos or tests, be explicit about which source path established the behavior you relied on.
