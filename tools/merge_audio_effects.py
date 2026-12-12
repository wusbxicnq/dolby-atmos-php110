#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""把 Dolby 的 library / effect 条目合并进系统原厂的 audio_effects.xml。

用法:
  python3 tools/merge_audio_effects.py \\
      --stock   audio_effects_stock.xml \\
      --snippet reference/audio_effects.snippet.xml \\
      --out     system/etc/audio_effects.xml

要点:
  * stock 必须是当前 ROM 里 /system/etc/audio_effects.xml 的原样导出，
    不要拿别的机型配置，否则会丢掉原厂效果。
  * snippet 里的 uuid 要换成素材自带的真实值，占位全 0 会被拒绝。
"""

import argparse
import sys
import xml.etree.ElementTree as ET

PLACEHOLDER_UUID = "00000000-0000-0000-0000-000000000000"


def die(msg):
    sys.exit("! " + msg)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--stock", required=True, help="原厂 audio_effects.xml")
    ap.add_argument("--snippet", required=True, help="要合并的条目模板")
    ap.add_argument("--out", required=True, help="输出路径")
    a = ap.parse_args()

    try:
        stock = ET.parse(a.stock).getroot()
    except ET.ParseError as e:
        die("stock XML 解析失败: %s" % e)
    try:
        snippet = ET.parse(a.snippet).getroot()
    except ET.ParseError as e:
        die("snippet XML 解析失败: %s" % e)

    if stock.tag != "audio_effects_conf":
        die("stock 根节点应为 <audio_effects_conf>，实际是 %r" % stock.tag)

    libs = stock.find("libraries")
    if libs is None:
        libs = ET.SubElement(stock, "libraries")
    effects = stock.find("effects")
    if effects is None:
        die("stock 里没有 <effects>，这份配置不常见，手工合并更安全")

    have_libs = {e.get("name") for e in libs}
    have_eff = {e.get("name") for e in effects}

    for lib in snippet.iter("library"):
        name = lib.get("name")
        if not name:
            continue
        if name in have_libs:
            print("= library %s 已存在，跳过" % name)
            continue
        libs.append(lib)
        have_libs.add(name)
        print("+ library %s -> %s" % (name, lib.get("path")))

    for eff in snippet.iter("effect"):
        name = eff.get("name")
        if not name:
            continue
        uuid = (eff.get("uuid") or "").strip().lower()
        if uuid in ("", PLACEHOLDER_UUID):
            die("effect %s 的 uuid 还是占位值，先填素材里的真实 UUID" % name)
        if not eff.get("library"):
            die("effect %s 缺少 library 属性" % name)
        if name in have_eff:
            print("= effect %s 已存在，跳过" % name)
            continue
        effects.append(eff)
        have_eff.add(name)
        print("+ effect %s (%s)" % (name, uuid))

    try:
        ET.indent(stock, space="    ")  # Python 3.9+
    except AttributeError:
        pass

    body = ET.tostring(stock, encoding="unicode")
    with open(a.out, "w", encoding="utf-8") as f:
        f.write('<?xml version="1.0" encoding="UTF-8"?>\n')
        f.write(body + "\n")
    print("=> 已写出 %s" % a.out)


if __name__ == "__main__":
    main()
