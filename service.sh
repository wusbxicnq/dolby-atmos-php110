#!/system/bin/sh
# 开机完成后校验效果是否被加载；可选重启 audioserver
MODDIR=${0%/*}
LOG=/data/adb/dolby_atmos_php110.log

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 5; done
sleep 20

ENABLE=0
RESTART_AUDIOSERVER=0
if [ -f "$MODDIR/config/dolby.conf" ]; then
  . "$MODDIR/config/dolby.conf"
fi

[ "${ENABLE:-0}" = "1" ] || exit 0

{
  echo "--- $(date '+%F %T') service"
  getprop | grep -i dolby
  dumpsys media.audio_flinger 2>/dev/null | grep -i -m 5 dolby
  if dumpsys media.audio_flinger 2>/dev/null | grep -qi dolby; then
    echo "result: dolby effect visible"
  else
    echo "result: dolby effect NOT found (检查 audio_effects.xml 与 .so 依赖)"
  fi
} >> "$LOG" 2>&1

if [ "${RESTART_AUDIOSERVER:-0}" = "1" ]; then
  echo "restart audioserver" >> "$LOG"
  setprop ctl.restart audioserver
fi
