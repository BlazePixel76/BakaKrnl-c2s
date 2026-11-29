#!/system/bin/sh
# BakaKrnl OTA Survival - post-boot check
#
# addon.d's restore can get clobbered by the updater's own boot.img flash,
# which runs AFTER addon.d on this device. This is the real safety net:
# after a full boot, check the running kernel.
#  - Same BakaKrnl as saved: nothing to do
#  - A different BakaKrnl (user updated the kernel): save it as the new backup
#  - Not BakaKrnl (an OTA put the stock kernel back): restore and reboot once

LOG=/data/bakakrnl/service.log
BACKUP_IMG=/data/bakakrnl/boot.img
EXPECTED_FILE=/data/bakakrnl/expected_release
BOOT_PART=/dev/block/by-name/boot
MARKER=/data/bakakrnl/.restore_attempted

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $1" >> "$LOG"; }

[ -f "$BACKUP_IMG" ] || { log "No backup image found, exiting"; exit 0; }
[ -f "$EXPECTED_FILE" ] || { log "No expected-release file found, exiting"; exit 0; }

CURRENT=$(uname -r)
EXPECTED=$(cat "$EXPECTED_FILE")

if [ "$CURRENT" = "$EXPECTED" ]; then
  log "Kernel OK ($CURRENT), nothing to do"
  rm -f "$MARKER"
  exit 0
fi

case "$CURRENT" in
  *BakaKrnl*)
    log "BakaKrnl updated: $EXPECTED -> $CURRENT, saving new backup"
    dd if="$BOOT_PART" of="$BACKUP_IMG" bs=4M >> "$LOG" 2>&1
    echo "$CURRENT" > "$EXPECTED_FILE"
    rm -f "$MARKER"
    log "Backup updated"
    exit 0
    ;;
esac

log "Stock kernel detected! Current=$CURRENT Expected=$EXPECTED"

if [ -f "$MARKER" ]; then
  log "Restore already attempted previously, not retrying automatically."
  log "Remove $MARKER to allow another attempt, or reinstall this module."
  exit 0
fi

log "Restoring $BACKUP_IMG to $BOOT_PART"
dd if="$BACKUP_IMG" of="$BOOT_PART" bs=4M >> "$LOG" 2>&1
touch "$MARKER"
log "Restore done, rebooting"
sync
reboot
