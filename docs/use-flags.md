# USE flags

Both are off by default. Enable them in `/etc/portage/package.use`.

## specified-edits

My own changes:

- Clang from `LLVM_SLOT` (20 to 24, only 23 tested)
- `gcompat` pinned to the tested commit
- old code updated in the window buttons applet

LLVM 24 is unreleased. It also needs `-llvm_slot_24` in `/etc/portage/profile/use.mask` and its keywords.

## werror

Treats compiler warnings as errors, which can help improve stability at times. Also applies warning fixes in `files/werror/` (only the applet has some so far). A newer compiler may break the build.

Why have it? Because it's fun to fix stuff, and it's my overlay after all.

## Compiler cache

Uses `ccache` (`FEATURES=ccache`, untested) or `sccache` (`SCCACHE_DIR`) if set up.
