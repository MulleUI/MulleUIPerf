# MulleUIPerf

Part of [MulleUI](https://github.com/MulleUI) — UIKit-shaped modular GUI libraries for mulle-objc.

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

Use [mulle-sde](https://mulle-sde.github.io/) to add MulleUIPerf to your project:

``` sh
mulle-sde add github:MulleUI/MulleUIPerf
```

To only add the sources of MulleUIPerf with dependency
sources use [clib](https://github.com/clibs/clib):


``` sh
clib install --out src/MulleUI MulleUI/MulleUIPerf
```

Add `-isystem src/MulleUI` to your `CFLAGS` and compile all the sources that were downloaded with your project.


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



