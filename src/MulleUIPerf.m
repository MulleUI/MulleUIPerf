//
//  MulleUIPerf.m
//  MulleUIPerf
//
//  Copyright (c) 2021 Nat! - Mulle kybernetiK.
//  All rights reserved.
//
//
//  Redistribution and use in source and binary forms, with or without
//  modification, are permitted provided that the following conditions are met:
//
//  Redistributions of source code must retain the above copyright notice, this
//  list of conditions and the following disclaimer.
//
//  Redistributions in binary form must reproduce the above copyright notice,
//  this list of conditions and the following disclaimer in the documentation
//  and/or other materials provided with the distribution.
//
//  Neither the name of Mulle kybernetiK nor the names of its contributors
//  may be used to endorse or promote products derived from this software
//  without specific prior written permission.
//
//  THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
//  AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
//  IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
//  ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
//  LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
//  CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
//  SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
//  INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
//  CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
//  ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
//  POSSIBILITY OF SUCH DAMAGE.
//
#import "MulleUIPerf.h"

#import "import-private.h"



#if defined(GL_VERSION_3_3) || defined(GL_ARB_timer_query)
    // OpenGL 3.3+ or with ARB_timer_query extension
    #define HAVE_MEM_GRAPH
#elif defined(GL_ES_VERSION_3_0)
    // OpenGL ES 3.0+
    #define HAVE_MEM_GRAPH
#endif


// https://github.com/nigels-com/glew/blob/master/auto/core/gl/GL_NVX_gpu_memory_info
#ifdef HAVE_MEM_GRAPH
# ifndef GL_GPU_MEM_INFO_TOTAL_AVAILABLE_MEM_NVX
#  define GL_GPU_MEM_INFO_TOTAL_AVAILABLE_MEM_NVX 0x9048
#  define GL_GPU_MEM_INFO_CURRENT_AVAILABLE_MEM_NVX 0x9049
# endif 
#endif


@implementation MulleUIPerf

- (instancetype) init
{
   initGraph( &_fps,      GRAPH_RENDER_FPS, "Frame Time");
   initGraph( &_cpuGraph, GRAPH_RENDER_MS, "CPU Time");
   initGraph( &_gpuGraph, GRAPH_RENDER_MS, "GPU Time");
#ifdef HAVE_MEM_GRAPH
   initGraph( &_memGraph, GRAPH_RENDER_PERCENT, "GPU Memory");
   _isMemoryGraphEnabled = YES;
#endif
   _cpuTime = -1.0;
   return( self);
}


- (void) setupTimers
{                       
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


- (BOOL) drawInContext:(CGContext *) context
{
   int          y;

   [context fontWithNameUTF8String:"sans"]; // load it

   // > display performance values for previous frame
   y = 5;
   renderGraph( context, 5, y, &_fps);
   y += 35 + 2;
   renderGraph( context, 5, y, &_cpuGraph);
   if( _gpuTimer.supported)
   {
      y += 35 + 2;
      renderGraph( context, 5, y, &_gpuGraph);
   }
#ifdef HAVE_MEM_GRAPH
   if( _isMemoryGraphEnabled)
   {
      y += 35 + 2;
      renderGraph( context, 5, y, &_memGraph);
   }
#endif
   return( YES);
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
   [self drawInContext:MULLE_OBJC_CLASS_CAST( CGContext, context)];
}


- (void) window:(UIWindow *) window
    didEndFrame:(struct CGFrameInfo *) info
graphicsContext:(id <UIGraphicsContext>) context
{
   float                  gpuTimes[3];
   int                    i;
   int                    n;
   mulle_absolutetime_t   now;
#ifdef HAVE_MEM_GRAPH
   GLint                  total;
   GLint                  unused;
#endif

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
