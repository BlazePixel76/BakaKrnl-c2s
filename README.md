<p align="center"><img src="assets/banner.png" alt="BakaKrnl" width="100%"></p>

> [!WARNING]
> **This project is archived.**
> My N20U is dead, so BakaKrnl is no longer maintained. V1.2.0 won't be released.
>
> - Last release: **V1.1.0** (plus the SuSFS beta), works on PixelOS 20261128 and LineageOS
> - Source stays here if anyone wants to fork it

> [!CAUTION]
> **Don't use the Survival module.**
> It restores a full old boot image after ROM updates, which can leave the phone stuck on the Samsung logo.
> If you have it installed, uninstall it before updating your ROM.

# BakaKrnl-c2s

Build scripts, config and manual hook patches for running [BakaSU](https://github.com/Baka-SU/BakaSU) (formerly ReSukiSU) on the Galaxy Note 20 Ultra (SM-N986B `c2s` and SM-N985F `c2slte`). Works on LineageOS 24 and PixelOS 17 (both Android 17).

Kernel source: https://github.com/BlazePixel76/android_kernel_samsung_universal9830 (branch `resukisu`, tag `v1.0.0-c2s`; SuSFS builds are on branch `susfs`)

You can't build from this repo alone. The fork above is the actual kernel, this repo just has the patches and scripts I use for it.

## What's in it

- Linux 4.19.325 (non-GKI), LineageOS universal9830 kernel
- BakaSU v4.2.0-rc3 with manual hooks (kprobes don't work on non-GKI 4.19)
- Hooked by hand: `execveat`, `faccessat`, `stat`/`newfstat`/`fstat64`, `sys_reboot`. The rest goes through LSM/input hooks.
- Stable builds have no root hiding, just root.
- **SuSFS beta:** SuSFS v2.4.0 built in, using BakaSU's SuSFS inline hooks instead of the manual ones. Manage it from the SuSFS section in the BakaSU Manager.

## Files

- `anykernel/`: AnyKernel3 template, one zip for every supported ROM and both variants
- `config/bakakrnl.fragment`: Kconfig fragment (KSU manual hook, kernel name)
- `patches/0001-resukisu-manual-hooks.patch`: the hooks, as a diff against the LineageOS commit in the patch header
- `scripts/build.sh`: builds the kernel with clang
- `scripts/pack.sh`: repacks a LineageOS boot.img and makes an Odin tar
- `scripts/pack-pixelos.sh`: same for PixelOS
- `survival/`: source of the Survival module

## Downloads

| Build | Release |
|---|---|
| LineageOS 24.0 & PixelOS 17 | [v1.1.0](https://github.com/BlazePixel76/BakaKrnl-c2s/releases/tag/v1.1.0) |
| SuSFS Beta 1 (AnyKernel3) | [susfs-beta1](https://github.com/BlazePixel76/BakaKrnl-c2s/releases/tag/susfs-beta1) |

v1.1.0: get the one that matches your ROM. PixelOS zips only work on the ROM build in the name, so reflash the matching one after every ROM update.

SuSFS beta: one AnyKernel3 zip for both ROMs, 5G and 4G. It keeps your ROM's ramdisk and only swaps the kernel. Only tested on PixelOS 5G so far.

Back up your boot first either way.

BakaSU Manager: grab the `manager-release` zip from [nightly.link](https://nightly.link/Baka-SU/BakaSU/workflows/build-manager/main), extract it and install the arm64-v8a APK.

## Building

1. Clone the kernel: `git clone --recurse-submodules -b resukisu https://github.com/BlazePixel76/android_kernel_samsung_universal9830`
   The patches are already in there. You only need this repo if you're rebasing onto a newer LineageOS commit.
   For SuSFS use `-b susfs` instead and enable the `KSU_SUSFS` options in your config (they replace `KSU_MANUAL_HOOK`).
2. Starting from a clean LineageOS checkout instead? Apply `patches/0001-resukisu-manual-hooks.patch`.
3. Merge `config/bakakrnl.fragment` into your defconfig.
4. Run `scripts/build.sh`, then `scripts/pack.sh <name>` (or `pack-pixelos.sh`).
5. Flash `<name>.tar` with Odin (AP), or put the Image in `anykernel/` and zip it. Keep a stock boot.img backup.

## Credits

- [LineageOS](https://github.com/lineageos) for the universal9830 kernel
- [weishu](https://github.com/tiann) and KernelSU, which all of this is based on
- [Baka-SU](https://github.com/Baka-SU/BakaSU) for the KernelSU fork and manual hooks
- [simonpunk](https://gitlab.com/simonpunk/susfs4ksu) for SuSFS
- [JackA1ltman](https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd) for the 4.19 SuSFS patch and inline hook script
- [osm0sis](https://github.com/osm0sis/AnyKernel3) for AnyKernel3

## License

Copyright © 2026 BlazePixel

GPL-2.0-only, see [LICENSE](LICENSE). The scripts are under the same license unless noted.
