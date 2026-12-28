# gentoo-musl-fixes

The Gentoo Musl Fixes & Patches Overlay. It contains very specific ebuilds and patches that are system specific. Use it if the fixes match your current setup.

It is for musl on amd64 with LLVM/Clang, not for GCC systems. Tested on one machine: musl 1.2.6, KDE Plasma 6.7, NVIDIA 595.112.13, GeForce RTX 4060.

## Add it

```sh
eselect repository add gentoo-musl-fixes git https://github.com/DokForL/gentoo-musl-fixes.git
emaint sync -r gentoo-musl-fixes
```

## `specified-edits` and compiler caches

By default the ebuilds behave like Gentoo's: they build with the compiler from your `make.conf` and apply only what a package needs to build and work.

The `specified-edits` USE flag adds my own changes:

- builds with the Clang that matches `LLVM_SLOT` (slots 20 to 24, only 23 tested)
- pins `gcompat` to the commit I tested (`nvidia-musl-compat`)
- updates old code in the window buttons applet: QML import versions, `foreach` and the legacy `metadata.desktop`

```sh
echo 'sys-libs/nvidia-musl-compat specified-edits' > /etc/portage/package.use/specified-edits
```

LLVM 24 is not released yet and Gentoo masks it. To use it, also put `-llvm_slot_24` in `/etc/portage/profile/use.mask` and accept keywords for the LLVM 24 packages.

The ebuilds use a compiler cache if you have set one up: `ccache` through `FEATURES=ccache`, or `sccache` through `SCCACHE_DIR`. `ccache` has not been tested.

## Profiles (optional)

The overlay has two profiles. `default` builds upstream source, changed only to fix errors that come from the musl/LLVM setup. Anything that changes a version is experimental, may not work on every system, and is left to `specified`. `specified` includes `default` and adds my personal choices, which you may or may not want. It follows my own system and the problems I run into, so it can change at any time.

Both are built on Gentoo's `default/linux/amd64/23.0/musl/llvm` (OpenRC) and use the distribution's LLVM, currently 23. The packages build without either profile.

`default` patches these packages if you install them:

- `app-shells/dash`: a use-after-free when locale variables change
- `net-misc/sunshine`: a missing C++ include
- `sys-apps/mission-center`: dynamic linking on musl

`specified` also:

- turns `specified-edits` on for this overlay's packages, and `werror` where a package has it
- unmasks the NVIDIA driver and `gcompat`, so you can skip that step below
- patches the login behaviour of ReGreet and gtkgreet
- patches an NVIDIA HDR colour fallback
- patches popup handling in `layer-shell-qt`

A patch that no longer applies to a newer version is skipped with a warning.

```sh
eselect profile list
eselect profile set gentoo-musl-fixes:default
```

Note your current profile first, so you can switch back.

### Taking one patch from `specified`

To use one of these patches while staying on `default`, copy it into your own Portage configuration:

```sh
mkdir -p /etc/portage/patches/gui-apps/ReGreet
cp /var/db/repos/gentoo-musl-fixes/profiles/specified/patches/gui-apps/ReGreet/auto-password-prompt.patch /etc/portage/patches/gui-apps/ReGreet/
```

Your copy does not update with the overlay, and if it stops applying, the build fails until you update or remove it.

## sys-libs/nvidia-musl-compat

Lets NVIDIA's proprietary (glibc) driver run on musl. It installs a small lock shim, two musl loader patches (IFUNC and static TLS) and a hook that patches the driver libraries at install time. With `specified-edits` it also pins `gcompat`, which is the only `gcompat` version tested.

This patches your C library, and a bad musl build can stop the system from booting. Keep a rescue USB and a copy of `/usr/lib/libc.so` first.

Gentoo masks the driver and `gcompat` on musl, and `gcompat` comes from GURU:

```sh
eselect repository enable guru
emaint sync -r guru
mkdir -p /etc/portage/profile /etc/portage/package.accept_keywords /etc/portage/package.license
printf '%s\n' x11-drivers/nvidia-drivers sys-libs/gcompat >> /etc/portage/profile/package.unmask
printf '%s\n' 'sys-libs/nvidia-musl-compat ~amd64' '=sys-libs/gcompat-9999 **' > /etc/portage/package.accept_keywords/nvidia-musl
echo 'x11-drivers/nvidia-drivers NVIDIA-r2' > /etc/portage/package.license/nvidia-musl
emerge --ask sys-libs/nvidia-musl-compat
emerge --oneshot sys-libs/musl sys-libs/gcompat x11-drivers/nvidia-drivers
```

Notes:

- Check your `package.unmask` and USE settings for `video_cards_nvidia`; the musl profile masks some NVIDIA flags too.
- The tested driver had `USE="-abi_x86_32 -tools"`. 32-bit libraries are not patched.
- The package writes into `/etc/portage/env/` and `/etc/portage/patches/`. If you already have files there, review them with `dispatch-conf`.
- Keep it installed. Removing it removes the hook and patches from later rebuilds.
- After changing this package, run the second `emerge` line again.

## kde-misc/kwin-effects-better-blur-dx

[Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx), built for Wayland only. Rebuild it after every `kde-plasma/kwin` update.

```sh
echo 'kde-misc/kwin-effects-better-blur-dx ~amd64' > /etc/portage/package.accept_keywords/better-blur
emerge --ask kde-misc/kwin-effects-better-blur-dx
```

Then turn off KWin's own Blur and turn on Better Blur DX in System Settings, Desktop Effects.

## kde-misc/applet-window-buttons6

[Window buttons](https://github.com/moodyhunter/applet-window-buttons6) for a Plasma 6 panel. It is always built as C++20, which current KWin headers need. With `werror` on, it also applies fixes for the deprecation and CMake warnings.

```sh
echo 'kde-misc/applet-window-buttons6 ~amd64' > /etc/portage/package.accept_keywords/window-buttons
emerge --ask kde-misc/applet-window-buttons6
```

## Warnings as errors (`werror`)

`werror` is a USE flag that treats compiler warnings as errors, which can help improve stability at times. It is off by default.

Why have it? Because it's fun to fix stuff, and it's my overlay after all.

All three packages have it. With the flag on, a package also applies any warning-fix patches in its `files/werror/` directory. Normal builds skip them. There are none yet: the current code builds without warnings on the tested setup. A newer compiler can add warnings and stop the build.

```sh
echo 'sys-libs/nvidia-musl-compat werror' > /etc/portage/package.use/werror
```

## Credits

- Lock shim and static TLS patch: [Chimera Linux cports PR 6531](https://github.com/chimera-linux/cports/pull/6531) (BSD-2-Clause). The TLS patch has two local fixes, described in its header.
- IFUNC patch: Alexey Kodanev, BellSoft. Same licence terms as musl (MIT).

## Licence

The ebuilds, driver hook and README are under the [GNU GPL version 2](LICENSE). Borrowed code keeps its own terms: `libnvcompat.c` is BSD-2-Clause (notice in the file), and the `musl` patches follow `musl`'s MIT licence. Software the ebuilds download is under its upstream licence.
