# Dolby Atmos Injector — OnePlus Ace 2V（骨架）

面向 **OnePlus Ace 2V（PHP110 / MT6983，ColorOS 13 / Android 13）** 的 Dolby 音效注入模块骨架，Magisk 与 KernelSU 通用。

> **重要：这个仓库默认不启用任何东西。** 里面没有任何 Dolby 的库文件（那是闭源的，不能也不该由我提供）。在你自己放入素材并生成 `audio_effects.xml` 之前，刷入它**不会改变任何声音**，只是装了一个空壳。

## 它做什么

Dolby 音效在 Android 上要同时满足三件事，缺一不可：

| 环节 | 文件 | 本模块负责 |
|---|---|---|
| 效果库 | `system/lib64/soundfx/libdolbyeffect.so` 等 | 提供放置位并挂载 |
| 效果注册 | `system/etc/audio_effects.xml` | 提供合并脚本，不改原厂条目 |
| 控制端 | `system/app/.../DolbyAtmos.apk` | 提供放置位并挂载 |

模块本身只做“把文件按 Magisk 的 system 覆盖机制挂上去”，不 patch 任何二进制。

## 目录

```
module.prop                     模块信息
config/dolby.conf               开关（ENABLE=0 默认骨架模式）
customize.sh                    安装脚本：读开关、铺 payload、设权限
post-fs-data.sh                 开机早期自检，写 /data/adb/dolby_atmos_php110.log
service.sh                      开机完成后校验并可选重启 audioserver
uninstall.sh                    清理日志
sepolicy.rule                   空壳，附带写法示例
payload/system/lib64/soundfx/   ← 放 Dolby 的 .so
payload/system/etc/             ← 放 Dolby 需要的 misc 配置
payload/system/app/             ← 放 Dolby 控制端 APK（可选）
reference/audio_effects.snippet.xml   要合并进原厂配置的条目模板
tools/merge_audio_effects.py    在 PC 上把模板合并进原厂 audio_effects.xml
tools/pack.sh                   打可直接刷入的 zip
```

## 使用流程

1. **取出你当前 ROM 的原厂配置**（必须同机型同版本，别用别人的）
   ```sh
   adb pull /system/etc/audio_effects.xml audio_effects_stock.xml
   ```

2. **放素材**：把 Dolby 的 `libdolbyeffect.so`（及其依赖）放进 `payload/system/lib64/soundfx/`，APK 放进 `payload/system/app/`。

3. **改模板**：把 `reference/audio_effects.snippet.xml` 里的 `uuid` 和 `library` 名换成素材里的真实值。

4. **合并生成配置**（需要 Python 3.9+）：
   ```sh
   python3 tools/merge_audio_effects.py \
       --stock audio_effects_stock.xml \
       --snippet reference/audio_effects.snippet.xml \
       --out system/etc/audio_effects.xml
   ```
   脚本会拒绝全 0 的占位 UUID，避免刷进去无声。

5. **打开开关并打包**：
   ```sh
   sed -i 's/^ENABLE=0/ENABLE=1/' config/dolby.conf
   bash tools/pack.sh        # 产物在 dist/
   ```
   刷入后重启，看 `/data/adb/dolby_atmos_php110.log` 里每个文件是否 `ok`。

## 现实约束（先看再动手）

- **素材必须同源。** Dolby 的效果库和音频 HAL、`audio_effects.xml` 的 ABI 是绑死的。拿别的平台/别的 ColorOS 大版本的库混进来，轻则无效，重则**整机无声**。优先找同为 MTK + ColorOS 13 且原生带 Dolby 的 OPPO/一加机型提取。
- **换掉 `audio_effects.xml` 是有风险的。** 它一旦格式不对，AudioFlinger 会丢掉全部效果，甚至起不来。先备份，出问题删掉模块即恢复（模块只是覆盖，不动真实分区）。
- **临时 root 下不建议装。** 你如果还在用 GhostLock 那种内存态 root，重启即失效，而模块要么靠 Magisk/KernelSU 的挂载机制、要么得每次开机重挂，体验很差。先解决持久 root 再谈音效。
- **Ace 2V 不缺 Dolby。** ColorOS 本身在部分版本就带 Dolby Atmos 开关；如果系统里已有，先确认你是要“补回来”还是“换版本”，别做重复注入。

## 许可

仓库内的脚本与文档为 MIT。Dolby 的库、APK、名称与商标归 Dolby Laboratories 所有，本仓库不包含、也不分发这些文件；请自行确保使用行为符合当地法律与你设备的授权条款。
