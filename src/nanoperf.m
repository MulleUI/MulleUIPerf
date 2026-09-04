//
//  nanoperf.m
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
#import "nanoperf.h"

#import "import-private.h"

#include <stdio.h>
#include <string.h>
#include <math.h>

#ifdef _MSC_VER
#define snprintf _snprintf
#elif !defined(__MINGW32__)
#include <iconv.h>
#endif


#if !defined( MULLE_UIPERF_NO_OPENGL) && defined( MULLE_CG_BACKEND_OPENGL)

#ifndef NO_GL_QUERY_PROTOTYPES
void  glBeginQuery( GLenum target, GLuint id);
void  glEndQuery( GLenum target);
void  glGetQueryObjectiv( GLuint id, GLenum pname, GLint * params);
#endif

void initGPUTimer(GPUtimer* timer)
{
	memset(timer, 0, sizeof(*timer));
}

void startGPUTimer(GPUtimer* timer)
{
	if (!timer->supported)
		return;
#ifdef GL_TIME_ELAPSED
	glBeginQuery(GL_TIME_ELAPSED, timer->queries[timer->cur % GPU_QUERY_COUNT] );
	timer->cur++;
#endif
}

int stopGPUTimer(GPUtimer* timer, float* times, int maxTimes)
{
	int n = 0;
	if (!timer->supported)
		return 0;

#ifdef GL_TIME_ELAPSED
   GLint available = 1;

	glEndQuery(GL_TIME_ELAPSED);
	while (available && timer->ret <= timer->cur) {
		glGetQueryObjectiv(timer->queries[timer->ret % GPU_QUERY_COUNT], GL_QUERY_RESULT_AVAILABLE, &available);
		if (available) {
		}
	}
#else
	(void) times;
	(void) maxTimes;
#endif
	return n;
}

#else  /* no OpenGL */

void initGPUTimer(GPUtimer* timer)  { memset(timer, 0, sizeof(*timer)); }
void startGPUTimer(GPUtimer* timer) { (void) timer; }
int  stopGPUTimer(GPUtimer* timer, float* times, int maxTimes)
{
	(void) timer; (void) times; (void) maxTimes;
	return 0;
}

#endif /* MULLE_UIPERF_NO_OPENGL / MULLE_CG_BACKEND_OPENGL */


void initGraph(PerfGraph* fps, int style, const char* name)
{
	memset(fps, 0, sizeof(PerfGraph));
	fps->style = style;
	strncpy(fps->name, name, sizeof(fps->name));
	fps->name[sizeof(fps->name)-1] = '\0';
}

void updateGraph(PerfGraph* fps, float frameTime)
{
	fps->head = (fps->head+1) % GRAPH_HISTORY_COUNT;
	fps->values[fps->head] = frameTime;
}

float getGraphAverage(PerfGraph* fps)
{
	int i;
	float avg = 0;
	for (i = 0; i < GRAPH_HISTORY_COUNT; i++) {
		avg += fps->values[i];
	}
	return avg / (float)GRAPH_HISTORY_COUNT;
}

void renderGraph(CGContext *context, float x, float y, PerfGraph* fps)
{
	int i;
	float avg, w, h;
	char str[64];

	avg = getGraphAverage(fps);

	w = 200;
	h = 35;

	CGContextBeginPath(context);
	CGContextRect(context, CGRectMake(x, y, w, h));
	CGContextFillColor(context, CGColorMakeWithRGBABytes(0,0,0,128));
	CGContextFill(context);

	CGContextBeginPath(context);
	CGContextMoveTo(context, CGPointMake(x, y+h));
	if (fps->style == GRAPH_RENDER_FPS) {
		for (i = 0; i < GRAPH_HISTORY_COUNT; i++) {
			float v = 1.0f / (0.00001f + fps->values[(fps->head+i) % GRAPH_HISTORY_COUNT]);
			float vx, vy;
			if (v > 80.0f) v = 80.0f;
			vx = x + ((float)i/(GRAPH_HISTORY_COUNT-1)) * w;
			vy = y + h - ((v / 80.0f) * h);
			CGContextLineTo(context, CGPointMake(vx, vy));
		}
	} else if (fps->style == GRAPH_RENDER_PERCENT) {
		for (i = 0; i < GRAPH_HISTORY_COUNT; i++) {
			float v = fps->values[(fps->head+i) % GRAPH_HISTORY_COUNT] * 1.0f;
			float vx, vy;
			if (v > 100.0f) v = 100.0f;
			vx = x + ((float)i/(GRAPH_HISTORY_COUNT-1)) * w;
			vy = y + h - ((v / 100.0f) * h);
			CGContextLineTo(context, CGPointMake(vx, vy));
		}
	} else {
		for (i = 0; i < GRAPH_HISTORY_COUNT; i++) {
			float v = fps->values[(fps->head+i) % GRAPH_HISTORY_COUNT] * 1000.0f;
			float vx, vy;
			if (v > 20.0f) v = 20.0f;
			vx = x + ((float)i/(GRAPH_HISTORY_COUNT-1)) * w;
			vy = y + h - ((v / 20.0f) * h);
			CGContextLineTo(context, CGPointMake(vx, vy));
		}
	}
	CGContextLineTo(context, CGPointMake(x+w, y+h));
	CGContextFillColor(context, CGColorMakeWithRGBABytes(255,192,0,128));
	CGContextFill(context);

	{
		CGFontID   fontID;

		fontID = CGContextFindFont(context, "sans");
		CGContextFontFaceId(context, fontID);
	}
	CGContextTextBackgroundColor(context, CGColorMakeWithRGBABytes(255,192,0,128));

	if (fps->name[0] != '\0') {
		CGContextFontSize(context, 14.0f);
		CGContextCombinedTextAlignment(context, CGTextAlignLeft|CGTextAlignTop);
		CGContextText(context, CGPointMake(x+3, y+1), fps->name, strlen(fps->name));
	}

	if (fps->style == GRAPH_RENDER_FPS) {
		CGContextFontSize(context, 18.0f);
		CGContextCombinedTextAlignment(context, CGTextAlignRight|CGTextAlignTop);
		CGContextTextColor(context, CGColorMakeWithRGBBytes(240,240,240));

		sprintf(str, "%.2f FPS", 1.0f / avg);
		CGContextText(context, CGPointMake(x+w-3, y+1), str, strlen(str));

		CGContextFontSize(context, 15.0f);
		CGContextCombinedTextAlignment(context, CGTextAlignRight|CGTextAlignBottom);
		CGContextTextColor(context, CGColorMakeWithRGBBytes(240,240,240));

		sprintf(str, "%.2f ms", avg * 1000.0f);
		CGContextText(context, CGPointMake(x+w-3, y+h-1), str, strlen(str));
	}
	else if (fps->style == GRAPH_RENDER_PERCENT) {
		CGContextFontSize(context, 18.0f);
		CGContextCombinedTextAlignment(context, CGTextAlignRight|CGTextAlignTop);
		CGContextTextColor(context, CGColorMakeWithRGBBytes(240,240,240));

		sprintf(str, "%.1f %%", avg * 1.0f);
		CGContextText(context, CGPointMake(x+w-3, y+1), str, strlen(str));
	} else {
		CGContextFontSize(context, 18.0f);
		CGContextCombinedTextAlignment(context, CGTextAlignRight|CGTextAlignTop);
		CGContextTextColor(context, CGColorMakeWithRGBBytes(240,240,240));

		sprintf(str, "%.2f ms", avg * 1000.0f);
		CGContextText(context, CGPointMake(x+w-3, y+1), str, strlen(str));
	}
}
