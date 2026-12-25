+++
author = "Feiyt"
title = "Microsoft Store 初始化失败"
date = "2025-07-11"
description = "修复 Microsoft Store 初始化失败"
tags = ["Windows 11","Power shell"]
categories = ["Windows","教程"]
series = [""]
aliases = [""]
+++


![](image.png)

微软商店无法打开，提示“Microsoft Store 初始化失败”。
运行环境：Windows 11 专业版 64位 中国大陆

解决方法：

打开"终端管理员（power shell）"→输入：

```bash
sfc /SCANNOW
```

（按下Enter键）

```bash
Dism /Online /Cleanup-Image /ScanHealth
```

（按下Enter键）

```bash
Dism /Online /Cleanup-Image /CheckHealth
```

（按下Enter键）

```bash
DISM /Online /Cleanup-image /RestoreHealth
```

（按下Enter键）


重启电脑，并再次输入：

```bash
Get-AppxPackage -AllUsers| Foreach{Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml"}
```

（按下Enter键）出现错误，请忽略。

```bash
sfc /SCANNOW
```

（按下Enter键）

```bash
wsreset
```
（按下Enter键）

等待片刻，将自动打开应用商店。