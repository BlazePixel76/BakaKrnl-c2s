#!/sbin/sh
#
# /system/addon.d/70-bakakrnl.sh
# Secondary layer: attempts to back up/restore BakaKrnl's boot.img during
# recovery's addon.d pass. On this device the updater's own boot.img flash
# runs AFTER this restore call, so it isn't reliable alone — the real
# safety net is service.sh, which checks post-boot instead.
#
[ -f /tmp/backuptool.functions ] && . /tmp/backuptool.functions

BOOT_PART=/dev/block/by-name/boot
BACKUP_IMG=/data/bakakrnl/boot.img

case "$1" in
  backup)
    mkdir -p /data/bakakrnl
    dd if="$BOOT_PART" of="$BACKUP_IMG" bs=4M
  ;;
  restore)
    if [ -f "$BACKUP_IMG" ]; then
      dd if="$BACKUP_IMG" of="$BOOT_PART" bs=4M
    fi
  ;;
esac
