### 0.0.3





* README now explains how to use MulleUIPerf as a cmake subproject, with git submodule setup and `target_link_libraries` examples
* API toc now references mulle-objc-tools instead of mulle-objc-list




* Prevent the release fallback from pulling in a sibling install (host or other configuration) that duplicates headers or escapes the target architecture
* Include, library, and framework fallback paths are now appended only when the primary SDK path does not already provide them

### 0.0.2




* README rewritten with usage example and links to API/Coder/Debugger/Verifier guides
* add `cola/usage.md` documenting project conventions and patterns for AI coding agents
* update coder and debugger guides to use the `[MulleUIPerf instance]` factory method
* reorganize API documentation (TOC) into `asset/dox/api/toc/index.md`
* add mulle-sde howto guides (build-system, dependencies, testing, debugging, styleguide)

### 0.0.1

Various small improvements
