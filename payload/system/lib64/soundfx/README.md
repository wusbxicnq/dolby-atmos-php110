# 放这里

Dolby 的效果库，通常是：

- `libdolbyeffect.so`
- 它依赖的 `libdolby*.so`（用 `readelf -d` 看 DT_NEEDED）

要求：

1. arm64-v8a，ELF 的 `soname` 与 `audio_effects.xml` 里 `<library path="...">` 一致
2. 来自**同为 MTK + ColorOS 13** 且原生带 Dolby 的机型，版本越接近 Ace 2V 越好
3. 放进来的文件会在安装时被删掉 README 后整体挂到 `/system/lib64/soundfx/`
