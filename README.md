# MulleUIPerf

#### Part of [MulleUI](https://github.com/MulleUI) — UIKit-shaped modular GUI libraries for mulle-objc.

The class `MulleUIPerf` (which shares its name with the library) wraps the
embedded **nanoperf** graph renderer in a convenient Objective-C class.
Instantiate it and make it the `-frameDelegate` of the `UIWindow` of your
choice to overlay a live FPS / CPU / GPU graph.



| Release Version                                       | Release Notes  | AI Documentation
|-------------------------------------------------------|----------------|---------------
| ![Mulle kybernetiK tag](https://img.shields.io/github/tag/MulleUI/MulleUIPerf.svg) [![Build Status](https://github.com/MulleUI/MulleUIPerf/workflows/CI/badge.svg)](//github.com/MulleUI/MulleUIPerf/actions) | [RELEASENOTES](RELEASENOTES.md) | [DeepWiki for MulleUIPerf](https://deepwiki.com/MulleUI/MulleUIPerf)




## Documentation & Guides

* [API Summary](asset/dox/api/toc)
* [Coder Guide](asset/howto/coder/mulle-ui-perf)
* [Debugger Guide](asset/howto/debugger/mulle-ui-perf)
* [Verifier Guide](asset/howto/verifier/mulle-ui-perf)

## Usage

Instantiate `MulleUIPerf` and install it as the window's frame delegate to
overlay a live FPS / CPU / GPU graph:

``` objc
#import <MulleUIPerf/MulleUIPerf.h>

int  main( void)
{
   UIApplication  *app;
   UIWindow       *window;
   MulleUIPerf    *perf;

   app    = [UIApplication sharedInstance];
   window = [UIWindow windowWithFrame:CGRectMake( 0.0, 0.0, 640.0, 480.0)
                      titleUTF8String:"Perf"
                            styleMask:UIWindowStyleMaskDefault];

   perf = [MulleUIPerf instance];
   [window setFrameDelegate:perf];

   [app addWindow:window];
   return( [app runApp]);
}
```


### You are here

![Overview](overview.dot.svg)





## Add





### Add MulleUIPerf as a cmake subproject

In your code include its header:

``` c
#include <MulleUIPerf/MulleUIPerf.h>
```

Add MulleUIPerf and its dependencies to your `CMakeLists.txt` with
[FetchContent](https://cmake.org/cmake/help/latest/module/FetchContent.html):

``` cmake
include( FetchContent)

include_directories( SYSTEM "${CMAKE_BINARY_DIR}/include")

set( STDTHREADS_TAG "master" CACHE STRING "branch or tag to fetch stdthreads from")

FetchContent_Declare( STDTHREADS
   GIT_REPOSITORY 
   GIT_TAG        "${STDTHREADS_TAG}")
FetchContent_MakeAvailable( STDTHREADS)

set( PTHREAD_TAG "master" CACHE STRING "branch or tag to fetch pthread from")

FetchContent_Declare( PTHREAD
   GIT_REPOSITORY 
   GIT_TAG        "${PTHREAD_TAG}")
FetchContent_MakeAvailable( PTHREAD)

set( MULLE__CORE_TAG "master" CACHE STRING "branch or tag to fetch mulle-core from")

FetchContent_Declare( MULLE__CORE
   GIT_REPOSITORY https://github.com/mulle-core/mulle-core.git
   GIT_TAG        "${MULLE__CORE_TAG}")
FetchContent_MakeAvailable( MULLE__CORE)

set( MULLE__CORE__ALL__LOAD_TAG "master" CACHE STRING "branch or tag to fetch mulle-core-all-load from")

FetchContent_Declare( MULLE__CORE__ALL__LOAD
   GIT_REPOSITORY https://github.com/mulle-core/mulle-core-all-load.git
   GIT_TAG        "${MULLE__CORE__ALL__LOAD_TAG}")
FetchContent_MakeAvailable( MULLE__CORE__ALL__LOAD)

set( MULLE__OBJC__RUNTIME_TAG "master" CACHE STRING "branch or tag to fetch mulle-objc-runtime from")

FetchContent_Declare( MULLE__OBJC__RUNTIME
   GIT_REPOSITORY https://github.com/mulle-objc/mulle-objc-runtime.git
   GIT_TAG        "${MULLE__OBJC__RUNTIME_TAG}")
FetchContent_MakeAvailable( MULLE__OBJC__RUNTIME)

set( MULLE__OBJC__DEBUG_TAG "master" CACHE STRING "branch or tag to fetch mulle-objc-debug from")

FetchContent_Declare( MULLE__OBJC__DEBUG
   GIT_REPOSITORY https://github.com/mulle-objc/mulle-objc-debug.git
   GIT_TAG        "${MULLE__OBJC__DEBUG_TAG}")
FetchContent_MakeAvailable( MULLE__OBJC__DEBUG)

set( MULLE__OBJC__CC_TAG "master" CACHE STRING "branch or tag to fetch mulle-objc-cc from")

FetchContent_Declare( MULLE__OBJC__CC
   GIT_REPOSITORY https://github.com/mulle-cc/mulle-objc-cc.git
   GIT_TAG        "${MULLE__OBJC__CC_TAG}")
FetchContent_MakeAvailable( MULLE__OBJC__CC)

set( MULLEOBJC_TAG "master" CACHE STRING "branch or tag to fetch MulleObjC from")

FetchContent_Declare( MULLEOBJC
   GIT_REPOSITORY https://github.com/mulle-objc/MulleObjC.git
   GIT_TAG        "${MULLEOBJC_TAG}")
FetchContent_MakeAvailable( MULLEOBJC)

set( MULLEOBJCTIMEFOUNDATION_TAG "master" CACHE STRING "branch or tag to fetch MulleObjCTimeFoundation from")

FetchContent_Declare( MULLEOBJCTIMEFOUNDATION
   GIT_REPOSITORY https://github.com/MulleFoundation/MulleObjCTimeFoundation.git
   GIT_TAG        "${MULLEOBJCTIMEFOUNDATION_TAG}")
FetchContent_MakeAvailable( MULLEOBJCTIMEFOUNDATION)

set( ZLIB_TAG "master" CACHE STRING "branch or tag to fetch zlib from")

FetchContent_Declare( ZLIB
   GIT_REPOSITORY https://github.com/madler/zlib.git
   GIT_TAG        "${ZLIB_TAG}")
FetchContent_MakeAvailable( ZLIB)

set( MULLE__GFX_TAG "master" CACHE STRING "branch or tag to fetch mulle-gfx from")

FetchContent_Declare( MULLE__GFX
   GIT_REPOSITORY https://github.com/mulle-gfx/mulle-gfx.git
   GIT_TAG        "${MULLE__GFX_TAG}")
FetchContent_MakeAvailable( MULLE__GFX)

set( MULLEUIBASE_TAG "master" CACHE STRING "branch or tag to fetch MulleUIBase from")

FetchContent_Declare( MULLEUIBASE
   GIT_REPOSITORY https://github.com/MulleUI/MulleUIBase.git
   GIT_TAG        "${MULLEUIBASE_TAG}")
FetchContent_MakeAvailable( MULLEUIBASE)

set( MULLEUIAPPLICATION_TAG "master" CACHE STRING "branch or tag to fetch MulleUIApplication from")

FetchContent_Declare( MULLEUIAPPLICATION
   GIT_REPOSITORY https://github.com/MulleUI/MulleUIApplication.git
   GIT_TAG        "${MULLEUIAPPLICATION_TAG}")
FetchContent_MakeAvailable( MULLEUIAPPLICATION)

set( MULLETHREAD_TAG "master" CACHE STRING "branch or tag to fetch MulleThread from")

FetchContent_Declare( MULLETHREAD
   GIT_REPOSITORY https://github.com/MulleFoundation/MulleThread.git
   GIT_TAG        "${MULLETHREAD_TAG}")
FetchContent_MakeAvailable( MULLETHREAD)

set( MULLEINVOCATIONQUEUE_TAG "master" CACHE STRING "branch or tag to fetch MulleInvocationQueue from")

FetchContent_Declare( MULLEINVOCATIONQUEUE
   GIT_REPOSITORY https://github.com/MulleFoundation/MulleInvocationQueue.git
   GIT_TAG        "${MULLEINVOCATIONQUEUE_TAG}")
FetchContent_MakeAvailable( MULLEINVOCATIONQUEUE)

set( MULLEUIPUREWINDOW_TAG "master" CACHE STRING "branch or tag to fetch MulleUIPureWindow from")

FetchContent_Declare( MULLEUIPUREWINDOW
   GIT_REPOSITORY https://github.com/MulleUI/MulleUIPureWindow.git
   GIT_TAG        "${MULLEUIPUREWINDOW_TAG}")
FetchContent_MakeAvailable( MULLEUIPUREWINDOW)

set( MULLEUIVIEW_TAG "master" CACHE STRING "branch or tag to fetch MulleUIView from")

FetchContent_Declare( MULLEUIVIEW
   GIT_REPOSITORY https://github.com/MulleUI/MulleUIView.git
   GIT_TAG        "${MULLEUIVIEW_TAG}")
FetchContent_MakeAvailable( MULLEUIVIEW)

set( MULLECA_TAG "master" CACHE STRING "branch or tag to fetch MulleCA from")

FetchContent_Declare( MULLECA
   GIT_REPOSITORY https://github.com/MulleUI/MulleCA.git
   GIT_TAG        "${MULLECA_TAG}")
FetchContent_MakeAvailable( MULLECA)

set( MULLEUIWINDOW_TAG "master" CACHE STRING "branch or tag to fetch MulleUIWindow from")

FetchContent_Declare( MULLEUIWINDOW
   GIT_REPOSITORY https://github.com/MulleUI/MulleUIWindow.git
   GIT_TAG        "${MULLEUIWINDOW_TAG}")
FetchContent_MakeAvailable( MULLEUIWINDOW)

set( M_TAG "master" CACHE STRING "branch or tag to fetch m from")

FetchContent_Declare( M
   GIT_REPOSITORY m
   GIT_TAG        "${M_TAG}")
FetchContent_MakeAvailable( M)

set( MULLECG_TAG "master" CACHE STRING "branch or tag to fetch MulleCG from")

FetchContent_Declare( MULLECG
   GIT_REPOSITORY https://github.com/MulleUI/MulleCG.git
   GIT_TAG        "${MULLECG_TAG}")
FetchContent_MakeAvailable( MULLECG)

set( MULLEGRAPHICS_TAG "master" CACHE STRING "branch or tag to fetch MulleGraphics from")

FetchContent_Declare( MULLEGRAPHICS
   GIT_REPOSITORY https://github.com/MulleUI/MulleGraphics.git
   GIT_TAG        "${MULLEGRAPHICS_TAG}")
FetchContent_MakeAvailable( MULLEGRAPHICS)

set( MULLEUICORE_TAG "master" CACHE STRING "branch or tag to fetch MulleUICore from")

FetchContent_Declare( MULLEUICORE
   GIT_REPOSITORY https://github.com/MulleUI/MulleUICore.git
   GIT_TAG        "${MULLEUICORE_TAG}")
FetchContent_MakeAvailable( MULLEUICORE)

set( MULLE__OBJC__TOOLS_TAG "master" CACHE STRING "branch or tag to fetch mulle-objc-tools from")

FetchContent_Declare( MULLE__OBJC__TOOLS
   GIT_REPOSITORY https://github.com/mulle-objc/mulle-objc-tools.git
   GIT_TAG        "${MULLE__OBJC__TOOLS_TAG}")
FetchContent_MakeAvailable( MULLE__OBJC__TOOLS)

set( MULLEUIPERF_TAG "master" CACHE STRING "branch or tag to fetch MulleUIPerf from")

FetchContent_Declare( MULLEUIPERF
   GIT_REPOSITORY https://github.com/MulleUI/MulleUIPerf.git
   GIT_TAG        "${MULLEUIPERF_TAG}")
FetchContent_MakeAvailable( MULLEUIPERF)

target_link_libraries( ${PROJECT_NAME} PUBLIC MulleUIPerf)
```

Or add to your mulle-sde project with:

``` sh
mulle-sde add github:MulleUI/MulleUIPerf
```

## Install

Use [mulle-sde](https://mulle-sde.github.io/) to build and install MulleUIPerf and all dependencies:

``` sh
mulle-sde install --prefix /usr/local \
   https://github.com/MulleUI/MulleUIPerf/archive/latest.tar.gz
```

### Manual Installation

Install the requirements:

| Requirements                                 | Description
|----------------------------------------------|-----------------------
| [MulleUICore](https://github.com/MulleUI/MulleUICore)             | Part of [MulleUI](https://github.com/MulleUI) — UIKit-shaped modular GUI libraries for mulle-objc.
| [mulle-objc-tools](https://github.com/mulle-objc/mulle-objc-tools)             | 📒 Lists mulle-objc runtime information contained in executables.

Download the latest [tar](https://github.com/MulleUI/MulleUIPerf/archive/refs/tags/latest.tar.gz) or [zip](https://github.com/MulleUI/MulleUIPerf/archive/refs/tags/latest.zip) archive and unpack it.

Install **MulleUIPerf** into `/usr/local` with [cmake](https://cmake.org):

``` sh
PREFIX_DIR="/usr/local"
cmake -B build                               \
      -DMULLE_SDK_PATH="${PREFIX_DIR}"       \
      -DCMAKE_INSTALL_PREFIX="${PREFIX_DIR}" \
      -DCMAKE_PREFIX_PATH="${PREFIX_DIR}"    \
      -DCMAKE_BUILD_TYPE=Release &&
cmake --build build --config Release &&
cmake --install build --config Release
```


## Author

[Nat!](https://mulle-kybernetik.com/weblog) for Mulle kybernetiK  



