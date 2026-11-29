#!/system/bin/sh
ui_print "- Running as: $(id)"
ui_print "- SELinux context: $(cat /proc/self/attr/current 2>/dev/null)"

ui_print "- Snapshotting current boot.img as the known-good BakaKrnl image"
mkdir -p /data/bakakrnl
dd if=/dev/block/by-name/boot of=/data/bakakrnl/boot.img bs=4M 2>/dev/null
uname -r > /data/bakakrnl/expected_release
rm -f /data/bakakrnl/.restore_attempted
ui_print "- Snapshot saved: $(cat /data/bakakrnl/expected_release)"

ui_print "- Installing BakaKrnl OTA survival script to /system/addon.d"

ROOT_DEV=$(mount | grep ' on / ' | cut -d' ' -f1)
ui_print "- Detected root device: $ROOT_DEV"

if [ -z "$ROOT_DEV" ]; then
  ui_print "! Could not determine root block device, skipping addon.d install"
else
  if ! touch /system/.rw_test 2>/dev/null; then
    ui_print "- / is read-only, attempting remount"
    mount -o remount,rw "$ROOT_DEV" /
    ui_print "- remount exit code: $?"
    SYSTEM_RW=true
  else
    ui_print "- / already writable"
    SYSTEM_RW=false
  fi

  if touch /system/.rw_test 2>/dev/null; then
    rm -f /system/.rw_test
    mkdir -p /system/addon.d
    cp "$MODPATH/addon.d/70-bakakrnl.sh" /system/addon.d/70-bakakrnl.sh
    chmod 755 /system/addon.d/70-bakakrnl.sh
    chcon u:object_r:system_file:s0 /system/addon.d/70-bakakrnl.sh 2>/dev/null
    ui_print "- addon.d script installed (secondary layer, not depended on)"
  else
    ui_print "! Could not remount rw, skipping addon.d install (not critical)"
  fi

  if [ "$SYSTEM_RW" = true ]; then
    mount -o remount,ro "$ROOT_DEV" /
  fi
fi

chmod 755 "$MODPATH/service.sh" 2>/dev/null

ui_print "- Done. Post-boot service will auto-restore BakaKrnl if an OTA reverts it."

touch "$MODPATH/skip_mount"
