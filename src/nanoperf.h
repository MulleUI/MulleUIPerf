#ifndef NANOPERF_H
#define NANOPERF_H

#import "import.h"

#ifdef __cplusplus
extern "C" {
#endif

enum GraphrenderStyle {
    GRAPH_RENDER_FPS,
    GRAPH_RENDER_MS,
    GRAPH_RENDER_PERCENT,
};

#define GRAPH_HISTORY_COUNT 100
struct PerfGraph {
	int style;
	char name[32];
	float values[GRAPH_HISTORY_COUNT];
	int head;
};
typedef struct PerfGraph PerfGraph;

@class CGContext;

MULLE_UI_PERF_GLOBAL
void initGraph(PerfGraph* fps, int style, const char* name);

MULLE_UI_PERF_GLOBAL
void updateGraph(PerfGraph* fps, float frameTime);

MULLE_UI_PERF_GLOBAL
void renderGraph(CGContext *context, float x, float y, PerfGraph* fps);

MULLE_UI_PERF_GLOBAL
float getGraphAverage(PerfGraph* fps);

#define GPU_QUERY_COUNT 5
struct GPUtimer {
	int supported;
	int cur, ret;
	unsigned int queries[GPU_QUERY_COUNT];
};
typedef struct GPUtimer GPUtimer;

MULLE_UI_PERF_GLOBAL
void initGPUTimer(GPUtimer* timer);

MULLE_UI_PERF_GLOBAL
void startGPUTimer(GPUtimer* timer);

MULLE_UI_PERF_GLOBAL
int stopGPUTimer(GPUtimer* timer, float* times, int maxTimes);

#ifdef __cplusplus
}
#endif

#endif // NANOPERF_H
