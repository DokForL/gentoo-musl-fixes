# gentoo-musl-fixes

Ebuilds and patches for Gentoo on musl with LLVM/Clang (amd64, not GCC). They are specific to my system, so use them if your setup matches. Tested on one machine: musl 1.2.6, Plasma 6.7, NVIDIA 595.112.13, RTX 4060.

Needs `dev-vcs/git` and `app-eselect/eselect-repository`. Some packages and patches also need the `guru` overlay.

```sh
eselect repository add gentoo-musl-fixes git https://github.com/DokForL/gentoo-musl-fixes.git
emaint sync -r gentoo-musl-fixes
```

| Package | What it does |
|---|---|
| `app-editors/zed` | Zed editor on musl |
| `sys-libs/nvidia-musl-compat` | runs NVIDIA's driver on musl |
| `kde-misc/kwin-effects-better-blur-dx` | better KWin blur |
| `kde-misc/applet-window-buttons6` | window buttons for a Plasma panel |

Docs: [packages](docs/packages.md), [USE flags](docs/use-flags.md), [profiles](docs/profiles.md).

| Folder | Contents |
|---|---|
| `app-editors/`, `kde-misc/`, `sys-libs/` | ebuilds and their patches |
| `profiles/` | `default` and `specified` |
| `eclass/` | shared ebuild code |
| `metadata/` | Portage settings |

## Credits and licence

[GPL-2](LICENSE). Lock shim (BSD-2-Clause) and static TLS patch from [Chimera Linux](https://github.com/chimera-linux/cports/pull/6531). IFUNC patch by Alexey Kodanev, BellSoft (MIT). Downloaded software keeps its own licence.
