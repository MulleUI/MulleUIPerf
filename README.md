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

Use [mulle-sde](//github.com/mulle-sde) to build and install MulleUIPerf and all dependencies:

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



