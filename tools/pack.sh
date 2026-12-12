#!/usr/bin/env bash
# 打一个可直接刷入的模块 zip（Magisk / KernelSU 通用）
set -euo pipefail
cd "$(dirname "$0")/.."

name="dolby_atmos_php110"
ver="$(sed -n 's/^version=//p' module.prop | head -n1)"
out="dist/${name}-${ver:-dev}.zip"

mkdir -p dist
rm -f "$out"

zip -r9 "$out" . \
  -x '.git/*' -x 'dist/*' -x 'tools/*' -x 'reference/*' \
  -x 'README.md' -x '.gitignore' >/dev/null

echo "=> $out"
echo "   刷入后用 'tail -f /data/adb/dolby_atmos_php110.log' 看自检结果"
