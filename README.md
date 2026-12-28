# gentoo-musl-fixes

The Gentoo Musl Fixes & Patches Overlay. It contains very specific ebuilds and patches that are system specific. Use it if the fixes match your current setup.

For **musl** on amd64. Tested on one machine: musl 1.2.6, KDE Plasma 6.7, NVIDIA 595.112.13, GeForce RTX 4060.

## Add it

```sh
eselect repository add gentoo-musl-fixes git https://github.com/DokForL/gentoo-musl-fixes.git
emaint sync -r gentoo-musl-fixes
```

## sys-libs/nvidia-musl-compat

Lets NVIDIA's proprietary (glibc) driver run on musl. It installs a small lock shim, two musl loader patches (IFUNC and static TLS), a hook that patches the driver libraries at install time, and a `gcompat` commit pin.

**This patches your C library.** A bad musl build can stop the system from booting. Keep a rescue USB and a copy of `/usr/lib/libc.so` first.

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

## Optional: warnings as errors (`werror`)

`werror` is a USE flag that treats compiler warnings as errors, which can help improve stability at times. It is off by default.

Why have it? Because it's fun to fix stuff, and it's my overlay after all.

With the flag on, a package also applies any warning-fix patches in its `files/werror/` directory. Normal builds skip them. There are none yet: the current code builds without warnings on the tested setup. A newer compiler can add warnings and stop the build.

```sh
echo 'sys-libs/nvidia-musl-compat werror' > /etc/portage/package.use/werror
```

## Credits

- Lock shim and static TLS patch: [Chimera Linux cports PR 6531](https://github.com/chimera-linux/cports/pull/6531) (BSD-2-Clause). The TLS patch has two local fixes, described in its header.
- IFUNC patch: Alexey Kodanev, BellSoft. Same licence terms as musl (MIT).

## Licence

The ebuilds, driver hook and README are under the [GNU GPL version 2](LICENSE). Borrowed code keeps its own terms: `libnvcompat.c` is BSD-2-Clause (notice in the file), and the `musl` patches follow `musl`'s MIT licence. Software the ebuilds download is under its upstream licence.
