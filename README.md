可可五笔（Windows 版）
=====================

基于 [中州韻輸入法引擎 / Rime](https://rime.im) 与 [小狼毫 / Weasel](https://github.com/rime/weasel)
前端制作的 Windows 定制发行版，内置可可五笔方案，装完即用。

本仓库：https://github.com/KeKeWubi/WinInOne-KeKeWubi

适用系统：Windows 8.1 / 10 / 11（64 位已实机验证）

安装
----

1. 运行 `WinInOne-KeKeWubi-*-installer.exe`。
2. 一路点「下一步」；在「安装选项」里选择要注册到的输入语言（简体中文或繁体中文）。
3. 安装程序在结束时自动完成部署，**无需**再手动点「重新部署」或做任何初始化。

安装完成后用 <kbd>Ctrl</kbd>+<kbd>Space</kbd> 或 <kbd>Win</kbd>+<kbd>Space</kbd> 切换到「可可五笔」即可打字。

安装目录固定为 `C:\Program Files\KeKeWuBi`，程序与 `data` 全部平铺在里面；以后升级直接覆盖这个目录，
不会出现带版本号的多套安装。

开箱即用
--------

安装包已内置下列内容，首次启动即可使用：

* 三套方案：**可可五笔 86**、**可可五笔 98**、**可可五笔 新世纪**；用 <kbd>Ctrl</kbd>+<kbd>`</kbd> 或 <kbd>F4</kbd> 切换。
* 配套词库（常用字 / 生僻字 / 系统字词）、万能 Z 反查表、临时拼音方案。
* 唯一上屏配置（整四码唯一时自动上屏）。
* 配置更新脚本 `tools\keke_wubi_update_Windows.bat`：安装时同时放到用户配置目录
  `%APPDATA%\Rime\tools`，双击即可从 [Rime-KeKeWubi](https://github.com/KeKeWubi/Rime-KeKeWubi)
  的发行包拉取最新方案与词库。

部署出错时的日志在 `%TEMP%\KeKeWuBi\kekewubi.*.INFO`。卸载不会删除用户配置目录
`%APPDATA%\Rime`，重装后自己改过的配置与词库仍然可用。

方案与词库的实际内容来自 [KeKeWubi/Rime-KeKeWubi](https://github.com/KeKeWubi/Rime-KeKeWubi)，
构建时按仓库根目录 `keke-data.lock` 里锁定的提交号拉取，因此发布包的配置是可复现的。

自定义与更新配置
----------------

* 用户改动请写在自己的用户目录（右键托盘图标 →「用户文件夹」），升级安装不会覆盖。
* 若要让新的上游配置进入安装包，把 `keke-data.lock` 里的提交号改成目标提交，重新构建即可。
* 「检查新版本」菜单打开的是本仓库的发行页，不会自动下载安装；本定制版不接入上游小狼毫的更新通道，
  以免被覆盖成官方版本。

来源与许可
----------

本发行版是若干开源项目的组合，各部分授权分别如下：

| 组成 | 来源 | 许可 |
| --- | --- | --- |
| Windows 前端程序（`WeaselServer.exe`、`WeaselTSF.dll`、`WeaselDeployer.exe`、`WeaselSetup.exe` 等） | [rime/weasel](https://github.com/rime/weasel) | GPLv3 |
| 输入法引擎 `rime.dll` | [rime/librime](https://github.com/rime/librime) | BSD-3-Clause |
| 五笔方案、词库、配置 | [KeKeWubi/Rime-KeKeWubi](https://github.com/KeKeWubi/Rime-KeKeWubi) | MIT，© 2026 苏轲 |
| 图标与品牌 | 可可五笔 | 随本项目发布 |

随安装包附带：

* `LICENSE.txt` —— GPLv3 全文（前端程序部分）。
* `LICENSE-KeKeWubi.txt` —— 可可五笔配置与词库的 MIT 许可声明。

GPLv3 要求分发衍生程序时提供对应源代码：本仓库即为该定制版的完整源代码，
构建方式见 `.github/workflows/ci.yml`。

反馈
----

问题与建议请提到 https://github.com/KeKeWubi/WinInOne-KeKeWubi/issues 。
