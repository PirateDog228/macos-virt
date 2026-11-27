# macos-virt

Experiment: boot an XNU built from Apple's open source (xnu-8796.141.3, macOS 13.5) on
**QEMU `virt`** (aarch64), and see how far a macOS arm64 userland gets.

This is a pruned fork of [dipa-studio/ios-sweet](https://github.com/dipa-studio/ios-sweet)
(MIT; the XNU board port, Group-1 GICv3 interrupt path, PSCI SMP, ramdisk/mockfs/HFS root,
AMFI/sandbox stand-ins, BearSSL crypto providers are all theirs). Everything specific to the
Redmi Note 10 Pro (UFS, USB, touch, PMIC, display stack, iPhone identity) was removed, see
`xnu/DROPPED.md`. Patch numbers are unchanged from ios-sweet so they can be traced upstream.

Not affiliated with Apple. Running macOS outside Apple hardware is restricted by Apple's
license; this repo contains no Apple binaries.

## Layout

| Path | What |
|---|---|
| `xnu/patches/` | 52 XNU patches + 3 stagers, applied in order on xnu-8796.141.3 |
| `.github/workflows/xnu.yml` | CI build on GitHub macOS runners (blacktop/darwin-xnu-build, pinned) |
| `tools/qemu-sweet.py` | boots a payload on `qemu virt` (GICv3, loader devices, framebuffer snapshot) |
| `tools/mkadt.py`, `adt.py` | build the Apple Device Tree (`--qemu` = virt GIC/timer values) |
| `tools/mkpayload.py` | kernel + ADT (+ `--ramdisk`) into one payload |
| `tools/mkiosroot.sh`, `mkinit.py`, `sweet-init.S` | HFS+ root builder, static test init |
| `tools/apply_series.sh` | offline check: do all patches apply in order on a clean xnu tree? |
| `tools/validate-repo.py` | patch/script sanity checks |

## Quick check (no macOS needed)

    git clone --depth 1 --branch xnu-8796.141.3 https://github.com/apple-oss-distributions/xnu xnu-base
    tools/apply_series.sh xnu/patches xnu-base /tmp/xnu-patched SWEET

The three stagers need `xcrun` and network and will report `STAGE FAIL` off macOS; that is
expected. The patch application result is what matters.

## Status

See `NOTES.md`.
