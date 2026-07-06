# MulleUIPerf

#### 📈 Performance Graph for MulleUICore


# MulleUIPerf

#### 📈 Performance Graph for MulleUICore

This is a wrapper of **nanoperf** in a convenient Objective-C class. You
instatiate it and make it the -frameDelegate of the UIWindow of your choice.





| Release Version                                       | Release Notes  | AI Documentation
|-------------------------------------------------------|----------------|---------------
| ![Mulle kybernetiK tag](https://img.shields.io/github/tag/MulleUI/MulleUIPerf.svg) [![Build Status](https://github.com/MulleUI/MulleUIPerf/workflows/CI/badge.svg)](//github.com/MulleUI/MulleUIPerf/actions) | [RELEASENOTES](RELEASENOTES.md) | [DeepWiki for MulleUIPerf](https://deepwiki.com/MulleUI/MulleUIPerf)






### You are here

![Overview](overview.dot.svg)





## Add

Use [mulle-sde](//github.com/mulle-sde) to add MulleUIPerf to your project:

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

Use [mulle-sde](//github.com/mulle-sde) to build and install MulleUIPerf and all dependencies:

``` sh
mulle-sde install --prefix /usr/local \
   https://github.com/MulleUI/MulleUIPerf/archive/latest.tar.gz
```

### Legacy Installation

Install the requirements:

| Requirements                                 | Description
|----------------------------------------------|-----------------------
| [MulleUICore](https://github.com/MulleUI/MulleUICore)             | 🌀 UI for mulle-objc - Desktop and Mobile
| [mulle-objc-list](https://github.com/mulle-objc/mulle-objc-list)             | 📒 Lists mulle-objc runtime information contained in executables.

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



