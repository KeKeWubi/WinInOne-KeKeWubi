# 下载 可可五笔（Windows）

可可五笔是把 **86 / 98 / 新世纪** 三套五笔方案合一的 Windows 输入法，基于 Rime
引擎与 [小狼毫 / Weasel](https://github.com/rime/weasel) 前端定制，装完即用。

* 适用系统：Windows 8.1 / 10 / 11（64 位已实机验证）
* 安装包内含三套方案、配套词库、万能 Z 反查与临时拼音，安装向导点完后自动部署
* 项目主页：<https://keke.kim/>
* 源码与问题反馈：<https://github.com/KeKeWubi/WinInOne-KeKeWubi>

## 下载

最新正式版（安装包与调试符号）：

**<https://github.com/KeKeWubi/WinInOne-KeKeWubi/releases/latest>**

文件名形如 `WinInOne-KeKeWubi-<版本号>-installer.exe`。每个 release 页面上都列出
对应资产的 SHA-256，下载后可用 `Get-FileHash .\WinInOne-KeKeWubi-*-installer.exe`
核对。

## 安装

1. 运行安装包，一路「下一步」；
2. 在「安装选项」里选择要注册到的输入语言（简体中文或繁体中文）；
3. 安装结束时自动完成部署，不需要再手动「重新部署」；
4. 用 <kbd>Ctrl</kbd>+<kbd>Space</kbd> 切换到「可可五笔」。

## 代码签名

本项目的 Windows 安装包与随包程序使用 **SignPath.io** 提供的免费代码签名，证书由
**SignPath Foundation** 签发。签名政策见
[CODE-SIGNING-POLICY.md](CODE-SIGNING-POLICY.md)。

当前状态：签名流程已接入构建流水线，通过 SignPath Foundation 审核后，发布的
Windows 安装包将全部带签名；未签名的历史版本可按上文的 SHA-256 自行核对。

## 许可与来源

* Windows 前端程序：来自 [rime/weasel](https://github.com/rime/weasel)，GPLv3；
* 输入法引擎：来自 [rime/librime](https://github.com/rime/librime)，BSD-3-Clause；
* 五笔方案与词库：来自 [KeKeWubi/Rime-KeKeWubi](https://github.com/KeKeWubi/Rime-KeKeWubi)，MIT，© 2026 苏轲。

本发行版与上游 Rime 项目无隶属关系。详见安装目录下的 `LICENSE.txt`、
`LICENSE-KeKeWubi.txt` 与 `README.txt`。
