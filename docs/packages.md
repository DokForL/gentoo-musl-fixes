# Packages

## sys-libs/nvidia-musl-compat

**This patches your C library.** A bad build can stop the system booting, so keep a rescue USB and a copy of `/usr/lib/libc.so`.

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

- The musl profile also masks some NVIDIA USE flags, such as `video_cards_nvidia`.
- Tested with `USE="-abi_x86_32 -tools"`. 32-bit libraries are not patched.
- It writes to `/etc/portage/env/` and `patches/`. Check existing files with `dispatch-conf`.
- Keep it installed, or later rebuilds lose the fix.
- After changing it, run the last line again.

## kde-misc/kwin-effects-better-blur-dx

```sh
echo 'kde-misc/kwin-effects-better-blur-dx ~amd64' > /etc/portage/package.accept_keywords/better-blur
emerge --ask kde-misc/kwin-effects-better-blur-dx
```

Wayland only. Enable it in place of Blur under Desktop Effects. Rebuild after every KWin update.

## kde-misc/applet-window-buttons6

```sh
echo 'kde-misc/applet-window-buttons6 ~amd64' > /etc/portage/package.accept_keywords/window-buttons
emerge --ask kde-misc/applet-window-buttons6
```

Built as C++20, which current KWin headers need.

## app-editors/zed

```sh
printf '%s\n' 'app-editors/zed ~amd64' '=dev-lang/rust-bin-1.100.0 ~amd64' '=dev-lang/rust-common-1.100.0 ~amd64' > /etc/portage/package.accept_keywords/zed
emerge --ask app-editors/zed::gentoo-musl-fixes
```

Either profile unmasks it. No calls or screen sharing (`collab`, untested, needs the `FireBurn` overlay). Needs 20 GB of disk.
