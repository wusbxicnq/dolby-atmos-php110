#!/system/bin/sh
# 开机早期自检：只记录状态，不修改系统
MODDIR=${0%/*}
LOG=/data/adb/dolby_atmos_php110.log

[ -d /data/adb ] || exit 0

ENABLE=0
DOLBY_LIB=libdolbyeffect.so
if [ -f "$MODDIR/config/dolby.conf" ]; then
  . "$MODDIR/config/dolby.conf"
fi

{
  echo "--- $(date '+%F %T') post-fs-data"
  echo "ENABLE=$ENABLE"
  for f in "$MODDIR/system/lib64/soundfx/$DOLBY_LIB" "$MODDIR/system/etc/audio_effects.xml"; do
    if [ -e "$f" ]; then echo "ok   $f"; else echo "miss $f"; fi
  done
} >> "$LOG" 2>&1
