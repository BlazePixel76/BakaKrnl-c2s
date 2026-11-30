### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers
## BakaKrnl for Galaxy Note 20 Ultra (c2s) by BlazePixel76

### AnyKernel setup
# global properties
properties() { '
kernel.string=BakaKrnl for Galaxy Note 20 Ultra (c2s) by BlazePixel76
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=c2s
device.name2=c2slte
device.name3=
supported.versions=17
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties


### AnyKernel install
# boot shell variables
BLOCK=/dev/block/by-name/boot;
IS_SLOT_DEVICE=0;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh;

# boot install
# split_boot + flash_boot: only the kernel gets replaced, the ROM's own
# ramdisk, dtb and patch level are kept, so one zip works on any c2s ROM
split_boot;
flash_boot;
## end boot install
