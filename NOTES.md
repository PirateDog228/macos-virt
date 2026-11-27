# NOTES (handoff)

Goal: XNU on QEMU `virt`, then a macOS arm64 userland. Keep this file current after each
milestone: record commits, CI run IDs, exact boot results; separate observations from guesses.

## State (2026-11-27)

- Series pruned from ios-sweet 0001-0081 to 52 patches. **Verified:** all apply in order on a
  clean xnu-8796.141.3 (`tools/apply_series.sh`), no dangling references to removed drivers
  (grep). **Not verified:** compiles (needs Xcode/CI), boots.
- Observation (from the ios-rosemary author, not reproduced here): a rosemary kernel built from
  the same base boots on `qemu virt` to BSD init, with timer INTID 27 and GICv3 working; it
  panicked only because `rd=md0` was given without `mkpayload.py --ramdisk`.
- QEMU can take >60 s to reach `IOFindBSDRoot` (RTC wait); use `--secs 150`.

## Plan

1. **CI build** of this series (`MACHINE_CONFIG=SWEET`), fix whatever the pruning broke.
2. **QEMU boot** with `mkadt.py --qemu`, `mkpayload.py --ramdisk` (static `sweet-init`), `rd=md0`.
   Expect `*** SWEET userspace: init running as PID 1 ***`.
3. **Mac identity** instead of iPhone10,3 (replaces dropped 0059): `compatible`, `model`,
   `target-type`, `/product` in the ADT, plus `kern_mib.c`. Source: the Mac DeviceTree in a macOS IPSW.
4. **macOS root**: HFS+ image from a macOS 13.x IPSW (cf. `tools/mkiosroot.sh`), launchd as PID 1.
5. **arm64e / PAC** (biggest unknown, guesses only):
   - system binaries on Apple Silicon macOS are arm64e; the kernel here is plain arm64 (0004, 0005);
   - xnu-8796 only has Apple-key PAC (`HAS_APPLE_PAC`) and VMAPPLE's paravirtualized PAC (HVC);
     there is no generic ARMv8.3 key switching;
   - cheap experiment first: run QEMU with `-cpu max` and leave the kernel without PAC, so keys are
     disabled and sign/auth instructions in userland should act as no-ops; see if dyld/launchd run;
   - if not, write a standard ARMv8.3 key layer (SCTLR_EL1.En*, APxxKey*_EL1 per task).
6. SMP (`-smp N`): 0065 uses `smc` for PSCI; `virt` defaults to `hvc` unless `virtualization=on`
   (from memory, check hw/arm/virt.c). 0065 also caps CPUs at `SWEET_SMP_MAX_CPUS` (6).
7. Later: virtio-blk root (needs a driver), virtio-net.

## Facts worth remembering

- Build base: macOS 13.5 -> xnu-8796.141.3 (blacktop/darwin-xnu-build, macos-14 runner, Xcode 15).
- `qemu-sweet.py` constants are sweet's framebuffer (`0x9c000000`, stride 4320); it works on virt
  because that address is plain RAM with `-m 4G`.
- No `shim/` here: QEMU's loader devices replace it.
