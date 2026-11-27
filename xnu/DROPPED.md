# Patches removed from the ios-sweet series

The series starts from ios-sweet `xnu/patches` 0001-0081 (xnu-8796.141.3, macOS 13.5).
Numbers are kept unchanged so every patch can be traced upstream; gaps are intentional.
29 of the 81 patches were removed because they only serve the Redmi Note 10 Pro hardware or
the iOS user interface. 52 `.patch` files remain, plus the 3 stagers listed below.

Pruning was checked by `tools/apply_series.sh` (all remaining patches apply in order on a
clean xnu-8796.141.3) and by grepping the result for references to the removed drivers
(none left). It has **not** been compiled: the build needs Xcode, so the first CI run is the
real test.

| Removed | What it was | Why it is not needed on `virt` |
|---|---|---|
| 0028 0030 0034 0069 | UFS root device (`bsd/dev/sweet_ufs.c`), writes, DMA, speed-ups | `virt` has no UFS; root comes from the ramdisk (`rd=md0`, 0021) |
| 0047 | persistent console log in the UFS driver | needs 0028; QEMU gives a serial/qmp log instead |
| 0054 0055 0066 0053 | process sampler, AKS sampler depth, crash fault region, SpringBoard crash scan | debug aids that depend on `sweet_ufs.c` / exception.c hunks; iOS-specific |
| 0060 0062 0063 0071 | keys, Goodix touch, power/battery (RPMh, SPMI), touch edge | phone input and PMIC hardware |
| 0058 0061 | HID event services, iPhone X display size | iOS touch stack |
| 0072-0077 0081 | USB device, ECM networking, link state | Qualcomm USB controller (QEMU can use virtio-net later) |
| 0046 0056 0067 0068 0079 | IOSurface/IOMobileFramebuffer shim, throttled present, console mute, display power | iOS display stack; no GPU on `virt`; text console (0003) stays |
| 0059 | iPhone10,3 identity (`kern_mib.c`, platform expert) | to be replaced by a Mac identity (see NOTES.md) |
| 0078 | 8-core (A55+A76) SMP | SM7150 topology; `virt` uses `-smp N` and 0065 |

## Kept stagers (run before the patches, from the xnu root)

`0019-stage-libpthread.sh`, `0020-stage-bearssl.sh`, `0026-stage-hfs.sh` fetch Apple's
libpthread/hfs and BearSSL into the tree. They exit early unless `MACHINE_CONFIG=SWEET`.
