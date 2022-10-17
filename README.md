# MulleUIPerf

#### 📈 Performance Graph for MulleUICore

This is a wrapper of **nanoperf** in a convenient Objective-C class. You
instatiate it and make it the -frameDelegate of the UIWindow of your choice.


## Add

Use [mulle-sde](//github.com/mulle-sde) to add MulleUIPerf to your project:

``` console
mulle-sde dependency add --c --github MulleUI MulleUIPerf
```

## Install

### mulle-sde

Use [mulle-sde](//github.com/mulle-sde) to build and install MulleUIPerf
and all its dependencies:

```
mulle-sde install --prefix /usr/local \
   https://github.com/MulleUI/MulleUIPerf/archive/latest.tar.gz
```

### Manual Installation


Install the requirements:

Requirements                                      | Description
--------------------------------------------------|-----------------------
[some-requirement](//github.com/some/requirement) | Some requirement

Install into `/usr/local`:

``` sh
cmake -B build \
      -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_PREFIX_PATH=/usr/local \
      -DCMAKE_BUILD_TYPE=Release &&
cmake --build build --config Release &&
cmake --install build --config Release
```

### Steal

Read [STEAL.md](//github.com/mulle-c11/dox/STEAL.md) on how to steal the
source code and incorporate it in your own projects.
