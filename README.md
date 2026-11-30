<p align="center"><img src="assets/banner.png" alt="BakaKrnl" width="100%"></p>

# BakaKrnl-c2s

Build scripts, config and manual hook patches for running [BakaSU](https://github.com/Baka-SU/BakaSU) (formerly ReSukiSU) on the Galaxy Note 20 Ultra 5G (SM-N986B, `c2s`). Works on LineageOS 24 and PixelOS 17 (both Android 17).

Kernel source: https://github.com/BlazePixel76/android_kernel_samsung_universal9830 (branch `resukisu`, tag `v1.0.0-c2s`)

You can't build from this repo alone. The fork above is the actual kernel, this repo just has the patches and scripts I use for it.

## What's in it

- Linux 4.19.325 (non-GKI), LineageOS universal9830 kernel
- BakaSU v4.2.0-rc3 with manual hooks (kprobes don't work on non-GKI 4.19)
- Hooked by hand: `execveat`, `faccessat`, `stat`/`newfstat`/`fstat64`, `sys_reboot`. The rest goes through LSM/input hooks.
- No SUSFS or root hiding, just root.

## Files

- `config/bakakrnl.fragment`: Kconfig fragment (KSU manual hook, kernel name)
- `patches/0001-resukisu-manual-hooks.patch`: the hooks, as a diff against the LineageOS commit in the patch header
- `scripts/build.sh`: builds the kernel with clang
- `scripts/pack.sh`: repacks boot.img and makes an Odin tar

## Downloads

| ROM | Release |
|---|---|
| LineageOS 24.0 | [v1.0.0](https://github.com/BlazePixel76/BakaKrnl-c2s/releases/tag/v1.0.0) |
| PixelOS 17 (build 20261122) | [4.2.0-rc3-pixelos-20261122](https://github.com/BlazePixel76/BakaKrnl-c2s/releases/tag/4.2.0-rc3-pixelos-20261122) |

Get the one that matches your ROM. PixelOS zips only work on the ROM build in the name, so reflash the matching one after every ROM update. Back up your stock boot first.

BakaSU Manager: grab the `manager-release` zip from [nightly.link](https://nightly.link/Baka-SU/BakaSU/workflows/build-manager/main), extract it and install the arm64-v8a APK.

## Building

1. Clone the kernel: `git clone --recurse-submodules -b resukisu https://github.com/BlazePixel76/android_kernel_samsung_universal9830`
   The patches are already in there. You only need this repo if you're rebasing onto a newer LineageOS commit.
2. Starting from a clean LineageOS checkout instead? Apply `patches/0001-resukisu-manual-hooks.patch`.
3. Merge `config/bakakrnl.fragment` into your defconfig.
4. Run `scripts/build.sh`, then `scripts/pack.sh <name>`.
5. Flash `<name>.tar` with Odin (AP). Keep a stock boot.img backup.

## Credits

- [LineageOS](https://github.com/lineageos) for the universal9830 kernel
- [weishu](https://github.com/tiann) and KernelSU, which all of this is based on
- [Baka-SU](https://github.com/Baka-SU/BakaSU) for the KernelSU fork and manual hooks

## License

Copyright © 2026 BlazePixel

GPL-2.0-only, see [LICENSE](LICENSE). The scripts are under the same license unless noted.
