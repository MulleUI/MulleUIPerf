//
// Copyright (c) 2021 Nat!, Mulle kybernetiK
//
#import "MulleUIPerf.h"

#import "import-private.h"


// #define HAVE_MEM_GRAPH

@implementation MulleUIPerf

- (instancetype) init
{
   initGraph( &_fps,      GRAPH_RENDER_FPS, "Frame Time");
   initGraph( &_cpuGraph, GRAPH_RENDER_MS, "CPU Time");
   initGraph( &_gpuGraph, GRAPH_RENDER_MS, "GPU Time");
#ifdef HAVE_MEM_GRAPH
   initGraph( &_memGraph, GRAPH_RENDER_PERCENT, "GPU Memory");
#endif
   _cpuTime = -1.0;
   return( self);
}


- (void) setupTimers
{                       
   float                  gpuTimes[3];
   mulle_absolutetime_t   t;

   _renderStartTimestamp = mulle_absolutetime_now();
   if( _firstRenderStartTimestamp == 0.0)
      _firstRenderStartTimestamp = _renderStartTimestamp;

   // > performance measurement
   if( _cpuTime == -1.0)
   {
      _cpuTime = 0.0;

      initGPUTimer( &_gpuTimer);
      _prevt = _renderStartTimestamp;
   }

   t      = _renderStartTimestamp;
   _dt    = t - _prevt;
   _prevt = t;

   startGPUTimer( &_gpuTimer);
}


- (void) drawInNVGcontext:(CGContext *) context
{
   NVGcontext   *vg;
   int          y;

   [context fontWithNameUTF8String:"sans"]; // load it

   vg = CGContextGetNVGContext( context);
   // > display performance values for previous frame
   y = 5;
   renderGraph( vg, 5,y, &_fps);
   y += 35 + 2;
   renderGraph( vg, 5, y, &_cpuGraph);
   if( _gpuTimer.supported)
   {
      y += 35 + 2;
      renderGraph( vg, 5, y, &_gpuGraph);
   }
#ifdef HAVE_MEM_GRAPH
   if( _isMemoryGraphEnabled)
   {
      y += 35 + 2;
      renderGraph( vg, 5, y, &_memGraph);
   }
#endif
}


- (void) window:(UIWindow *) window
 willBeginFrame:(struct CGFrameInfo *) info
graphicsContext:(id <UIGraphicsContext>) context
{
   [self setupTimers];
}

- (void)  window:(UIWindow *) window
   willDrawFrame:(struct CGFrameInfo *) info
 graphicsContext:(id <UIGraphicsContext>) context
{
}


- (void) window:(UIWindow *) window
   didDrawFrame:(struct CGFrameInfo *) info
graphicsContext:(id <UIGraphicsContext>) context
{
   [self drawInNVGcontext:(CGContext *) context];
}


- (void) window:(UIWindow *) window
    didEndFrame:(struct CGFrameInfo *) info
graphicsContext:(id <UIGraphicsContext>) context
{
   float                  gpuTimes[3];
   int                    i;
   int                    n;
   GLint                  total;
   GLint                  unused;
   mulle_absolutetime_t   now;

   // > get performance values for current frame
   updateGraph( &_fps, _dt);

   now = mulle_absolutetime_now();
   _cpuTime = now - _prevt;
   updateGraph( &_cpuGraph, _cpuTime);

#ifdef HAVE_MEM_GRAPH
   if( _isMemoryGraphEnabled)
   {
      total = 0;
      glGetIntegerv(GL_GPU_MEM_INFO_TOTAL_AVAILABLE_MEM_NVX, &total);
      unused = 0;
      glGetIntegerv(GL_GPU_MEM_INFO_CURRENT_AVAILABLE_MEM_NVX, &unused);
      if( total)
         updateGraph(&_memGraph, unused * 100.0 / total);
   }
#endif
   // We may get multiple results.
   n = stopGPUTimer(&_gpuTimer, gpuTimes, 3);
   for (i = 0; i < n; i++)
      updateGraph(&_gpuGraph, gpuTimes[i]);

}

@end
