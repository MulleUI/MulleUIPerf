#define MULLE_UI_PERF_VERSION  ((0 << 20) | (0 << 8) | 1)

//
// Copyright (c) 2021 Nat!, Mulle kybernetiK
//
// prefer a local CGContext over one in import.h
// we want "import.h" always anyway
#import "import.h"

#import "nanoperf.h"

// just to query if we are there
#define MULLE_UI_PERF


@class CGContext;


@interface MulleUIPerf : NSObject <UIWindowFrameDelegate>
{
   // perf measurements
   mulle_relativetime_t   _dt;
   mulle_relativetime_t   _prevt;
   mulle_relativetime_t   _cpuTime;
   struct PerfGraph       _fps;
   struct PerfGraph       _cpuGraph;
   struct PerfGraph       _gpuGraph;
   struct PerfGraph       _memGraph;
   struct GPUtimer        _gpuTimer;
   mulle_absolutetime_t   _renderStartTimestamp;
   mulle_absolutetime_t   _firstRenderStartTimestamp;
}


@property( assign, setter=setMemoryGraphEnabled:) BOOL   isMemoryGraphEnabled;

@end
