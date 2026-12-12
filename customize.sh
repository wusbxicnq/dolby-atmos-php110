#!/system/bin/sh
# Dolby Atmos Injector — 安装脚本（骨架版，Magisk / KernelSU 通用）
SKIPUNZIP=0

ui_print "*******************************"
ui_print " Dolby Atmos Injector (skeleton)"
ui_print " 目标: OnePlus Ace 2V / PHP110"
ui_print "*******************************"

[ "$ARCH" = "arm64" ] || abort "! 仅支持 arm64 设备"

CONF="$MODPATH/config/dolby.conf"
ENABLE=0
[ -f "$CONF" ] && . "$CONF"
ui_print "- ENABLE=${ENABLE:-0}"

if [ "${ENABLE:-0}" != "1" ]; then
  ui_print "- 骨架模式：不挂载任何文件"
  rm -rf "$MODPATH/system"
else
  if [ ! -d "$MODPATH/payload/system" ]; then
    abort "! ENABLE=1 但 payload/system 不存在，先把 Dolby 文件放进去"
  fi
  if [ ! -f "$MODPATH/system/etc/audio_effects.xml" ]; then
    ui_print "! 缺少 system/etc/audio_effects.xml"
    ui_print "! 先用 tools/merge_audio_effects.py 生成，否则效果不会被注册"
  fi

  ui_print "- 铺设 payload/system"
  mkdir -p "$MODPATH/system"
  cp -af "$MODPATH/payload/system/." "$MODPATH/system/"
  find "$MODPATH/system" -name "README.md" -delete 2>/dev/null
  find "$MODPATH/system" -name ".keep" -delete 2>/dev/null

  SOUNDFX="$(find "$MODPATH/system" -name "*.so" -type f 2>/dev/null | wc -l)"
  ui_print "- 找到 $SOUNDFX 个 .so"
  [ "$SOUNDFX" -eq 0 ] && ui_print "! 没有 .so，刷进去不会有效果"

  set_perm_recursive "$MODPATH/system" 0 0 0755 0644
fi

set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in post-fs-data.sh service.sh uninstall.sh customize.sh; do
  [ -f "$MODPATH/$f" ] && set_perm "$MODPATH/$f" 0 0 0755
done

rm -rf "$MODPATH/payload" "$MODPATH/tools" "$MODPATH/reference" 2>/dev/null
ui_print "- 安装完成"
