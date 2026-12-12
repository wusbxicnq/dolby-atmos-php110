# 放这里（可选）

Dolby 的控制端 APK，例如某个带 Dolby Atmos 开关的机型提取出来的
`DolbyAtmos.apk`。放进本目录下的子目录即可，例如：

```
payload/system/app/DolbyAtmos/DolbyAtmos.apk
```

APK 通常依赖同源的 framework 服务或权限，跨 ROM 直接搬大概率打不开界面；
先确认签名与权限，再决定是否打包。
