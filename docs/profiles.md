# Profiles

Optional. Both build on Gentoo's `default/linux/amd64/23.0/musl/llvm` (OpenRC, LLVM 23).

| Profile | Contents |
|---|---|
| `default` | upstream source, changed only for musl/LLVM errors: `dash`, Sunshine, Mission Center, Zed |
| `specified` | `default` plus my choices. Experimental, and may change at any time |

`specified` turns on `specified-edits` and `werror`, unmasks the NVIDIA driver and `gcompat`, and patches ReGreet, gtkgreet, `layer-shell-qt` and NVIDIA HDR.

```sh
eselect profile list    # note your current one first
eselect profile set gentoo-musl-fixes:default
```

Patches that no longer apply are skipped with a warning.

To take one patch from `specified`:

```sh
mkdir -p /etc/portage/patches/gui-apps/ReGreet
cp /var/db/repos/gentoo-musl-fixes/profiles/specified/patches/gui-apps/ReGreet/auto-password-prompt.patch /etc/portage/patches/gui-apps/ReGreet/
```

That copy won't update, and the build fails if it stops applying.
