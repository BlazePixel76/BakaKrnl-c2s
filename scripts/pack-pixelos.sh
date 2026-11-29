#!/bin/bash
set -e
# Packs BakaKrnl with the ramdisk/dtb from a PixelOS boot.img
# Extract first: unpack_bootimg.py --boot_img boot.img --out ~/bakakrnl-pixelos/extracted
T=/home/BlazePixel/kernel-build
W=/home/blazepixel/bakakrnl-pixelos
MK=$T/tools/mkbootimg/mkbootimg.py
AVB=$T/tools/avb/avbtool.py
NAME=${1:-BakaKrnl-pixelos}
PATCH=${2:-2026-11}
mkdir -p "$W/output"
python3 $MK --header_version 2 \
  --kernel $T/kernel/out/arch/arm64/boot/Image --ramdisk "$W/extracted/ramdisk" --dtb "$W/extracted/dtb" \
  --base 0x10000000 --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 \
  --second_offset 0x00000000 --tags_offset 0x00000100 --dtb_offset 0x00000000 \
  --pagesize 2048 --os_version 17.0.0 --os_patch_level $PATCH \
  -o "$W/output/$NAME.img"
python3 $AVB add_hash_footer --image "$W/output/$NAME.img" \
  --partition_size 61865984 --partition_name boot --algorithm NONE \
  --prop com.android.build.boot.os_version:17
cd "$W/output" && cp $NAME.img boot.img && tar -H ustar -cf $NAME.tar boot.img && rm boot.img
ls -l "$W/output/$NAME.img" "$W/output/$NAME.tar"
