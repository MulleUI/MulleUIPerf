//
// Copyright (c) 2021 Nat!, Mulle kybernetiK
//
// prefer a local CGContext over one in import.h
// we want "import.h" always anyway
#import "import.h"

#import "nanoperf.h"


@class CGContext;


@interface MulleUIPerf : NSObject <UIWindowRenderDelegate>
{
   // perf measurements
   double             _dt;
   double             _prevt;
   double             _cpuTime;
   struct PerfGraph   _fps;
   struct PerfGraph   _cpuGraph;
   struct PerfGraph   _gpuGraph;
   struct PerfGraph   _memGraph;
   struct GPUtimer    _gpuTimer;
   CAAbsoluteTime     _renderStartTimestamp;
   CAAbsoluteTime     _firstRenderStartTimestamp;
}


@property( assign, setter=setMemoryGraphEnabled:) BOOL   isMemoryGraphEnabled;

- (void) windowWillBeginRender:(UIWindow *) window;

- (void) windowWillEndRender:(UIWindow *) window;

- (void) windowDidEndRender:(UIWindow *) window;

@end
