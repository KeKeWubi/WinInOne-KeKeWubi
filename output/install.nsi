; weasel installation script
!include FileFunc.nsh
!include LogicLib.nsh
!include MUI2.nsh
!include x64.nsh
!include winVer.nsh

Unicode true

;--------------------------------
; General

!ifndef WEASEL_VERSION
!define WEASEL_VERSION 0.1.0
!endif

!ifndef WEASEL_BUILD
!define WEASEL_BUILD 0
!endif

; 安装目录永远固定为 WinInOne，新版本原地覆盖升级，不再带版本号
; 安装目录固定为 Program Files\KeKeWuBi，程序与 data 全部平铺在里面
!define WEASEL_ROOT $INSTDIR
!define REG_UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Weasel"

; The name of the installer
Name "可可五笔 ${WEASEL_VERSION}"

; The file to write
OutFile "archives\WinInOne-KeKeWubi-${PRODUCT_VERSION}-installer.exe"

VIProductVersion "${WEASEL_VERSION}.${WEASEL_BUILD}"
VIAddVersionKey /LANG=2052 "ProductName" "可可五笔"
VIAddVersionKey /LANG=2052 "Comments" "Powered by RIME | 中州韻輸入法引擎"
VIAddVersionKey /LANG=2052 "CompanyName" "苏轲"
VIAddVersionKey /LANG=2052 "LegalCopyright" "Copyleft RIME Developers"
VIAddVersionKey /LANG=2052 "FileDescription" "可可五笔输入法（Windows）"
VIAddVersionKey /LANG=2052 "FileVersion" "${PRODUCT_VERSION}"
VIAddVersionKey /LANG=2052 "ProductVersion" "${PRODUCT_VERSION}"

!define MUI_ICON ..\resource\weasel.ico
SetCompressor /SOLID lzma


; Request application privileges for Windows Vista
RequestExecutionLevel admin

;--------------------------------

; Pages

!insertmacro MUI_PAGE_LICENSE "LICENSE.txt"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

;--------------------------------

; Languages

!insertmacro MUI_LANGUAGE "TradChinese"
LangString DISPLAYNAME ${LANG_TRADCHINESE} "可可五笔輸入法"
LangString LNKFORMANUAL ${LANG_TRADCHINESE} "【可可五笔】說明書"
LangString LNKFORSETTING ${LANG_TRADCHINESE} "【可可五笔】輸入法設定"
LangString LNKFORDICT ${LANG_TRADCHINESE} "【可可五笔】用戶詞典管理"
LangString LNKFORSYNC ${LANG_TRADCHINESE} "【可可五笔】用戶資料同步"
LangString LNKFORDEPLOY ${LANG_TRADCHINESE} "【可可五笔】重新部署"
LangString LNKFORSERVER ${LANG_TRADCHINESE} "可可五笔算法服務"
LangString LNKFORUSERFOLDER ${LANG_TRADCHINESE} "【可可五笔】用戶文件夾"
LangString LNKFORAPPFOLDER ${LANG_TRADCHINESE} "【可可五笔】程序文件夾"
LangString LNKFORUPDATER ${LANG_TRADCHINESE} "【可可五笔】檢查新版本"
LangString LNKFORSETUP ${LANG_TRADCHINESE} "【可可五笔】安裝選項"
LangString LNKFORUNINSTALL ${LANG_TRADCHINESE} "卸載可可五笔"
LangString CONFIRMATION ${LANG_TRADCHINESE} "安裝前，請先卸載舊版本的可可五笔。$\n$\n按下「確定」移除舊版本，按下「取消」放棄本次安裝。"
LangString SYSTEMVERSIONNOTOK ${LANG_TRADCHINESE} "您的系统不被支持，最低系統要求:Windows 8.1!"
LangString AUTOCHKUPDATE ${LANG_TRADCHINESE} "自動檢查版本更新？"

!insertmacro MUI_LANGUAGE "SimpChinese"
LangString DISPLAYNAME ${LANG_SIMPCHINESE} "可可五笔输入法"
LangString LNKFORMANUAL ${LANG_SIMPCHINESE} "【可可五笔】说明书"
LangString LNKFORSETTING ${LANG_SIMPCHINESE} "【可可五笔】输入法设定"
LangString LNKFORDICT ${LANG_SIMPCHINESE} "【可可五笔】用户词典管理"
LangString LNKFORSYNC ${LANG_SIMPCHINESE} "【可可五笔】用户资料同步"
LangString LNKFORDEPLOY ${LANG_SIMPCHINESE} "【可可五笔】重新部署"
LangString LNKFORSERVER ${LANG_SIMPCHINESE} "可可五笔算法服务"
LangString LNKFORUSERFOLDER ${LANG_SIMPCHINESE} "【可可五笔】用户文件夹"
LangString LNKFORAPPFOLDER ${LANG_SIMPCHINESE} "【可可五笔】程序文件夹"
LangString LNKFORUPDATER ${LANG_SIMPCHINESE} "【可可五笔】检查新版本"
LangString LNKFORSETUP ${LANG_SIMPCHINESE} "【可可五笔】安装选项"
LangString LNKFORUNINSTALL ${LANG_SIMPCHINESE} "卸载可可五笔"
LangString CONFIRMATION ${LANG_SIMPCHINESE} '安装前，请先卸载旧版本的可可五笔。$\n$\n点击 "确定" 移除旧版本，或点击 "取消" 放弃本次安装。'
LangString SYSTEMVERSIONNOTOK ${LANG_SIMPCHINESE} "您的系統不被支持，最低系统要求:Windows 8.1!"
LangString AUTOCHKUPDATE ${LANG_SIMPCHINESE} "自动检查版本更新？"

!insertmacro MUI_LANGUAGE "English"
LangString DISPLAYNAME ${LANG_ENGLISH} "Weasel"
LangString LNKFORMANUAL ${LANG_ENGLISH} "Weasel Manual"
LangString LNKFORSETTING ${LANG_ENGLISH} "Weasel Settings"
LangString LNKFORDICT ${LANG_ENGLISH} "Weasel Dictionary Manager"
LangString LNKFORSYNC ${LANG_ENGLISH} "Weasel Sync User Profile"
LangString LNKFORDEPLOY ${LANG_ENGLISH} "Weasel Deploy"
LangString LNKFORSERVER ${LANG_ENGLISH} "Weasel Server"
LangString LNKFORUSERFOLDER ${LANG_ENGLISH} "Weasel User Folder"
LangString LNKFORAPPFOLDER ${LANG_ENGLISH} "Weasel App Folder"
LangString LNKFORUPDATER ${LANG_ENGLISH} "Weasel Check for Updates"
LangString LNKFORSETUP ${LANG_ENGLISH} "Weasel Installation Preference"
LangString LNKFORUNINSTALL ${LANG_ENGLISH} "Uninstall Weasel"
LangString CONFIRMATION ${LANG_ENGLISH} "Before installation, please uninstall the old version of Weasel.$\n$\nPress 'OK' to remove the old version, or 'Cancel' to abort installation."
LangString SYSTEMVERSIONNOTOK ${LANG_ENGLISH} "Your system not supported, minimium system required: Windows 8.1!"
LangString AUTOCHKUPDATE ${LANG_ENGLISH} "Automatically check for updates?"

;--------------------------------

Function .onInit
  ; if not version >= 8.1, quit and MessageBox(if not silent)
  ${IfNot} ${AtLeastWin8.1}
    IfSilent toquit
    MessageBox MB_OK '$(SYSTEMVERSIONNOTOK)'
toquit:
    Quit
  ${EndIf}

  ; 安装目录固定为 Program Files\KeKeWuBi，升级时也照旧覆盖这一处，
  ; 所以不再沿用注册表里的旧路径
  ; install x64 build for NativeARM64_WINDOWS11 and NativeAMD64_WINDOWS11
  ${If} ${AtLeastWin11} ; Windows 11 and above
    ${If} ${IsNativeARM64}
      StrCpy $INSTDIR "$PROGRAMFILES64\KeKeWuBi"
    ${ElseIf} ${IsNativeAMD64}
      StrCpy $INSTDIR "$PROGRAMFILES64\KeKeWuBi"
    ${Else}
      StrCpy $INSTDIR "$PROGRAMFILES\KeKeWuBi"
    ${Endif}
  ; install x64 build for NativeAMD64_BELLOW_WINDOWS11
  ${Else} ; Windows 10 or bellow
    ${If} ${IsNativeAMD64}
      StrCpy $INSTDIR "$PROGRAMFILES64\KeKeWuBi"
    ${Else}
      StrCpy $INSTDIR "$PROGRAMFILES\KeKeWuBi"
    ${Endif}
  ${Endif}
  ReadRegStr $R0 HKLM \
  "Software\Microsoft\Windows\CurrentVersion\Uninstall\Weasel" \
  "UninstallString"
  StrCmp $R0 "" done

  StrCpy $0 "Upgrade"
  IfSilent uninst 0
  MessageBox MB_OKCANCEL|MB_ICONINFORMATION "$(CONFIRMATION)" IDOK uninst
  Abort

uninst:
  ; Backup data directory from previous installation, user files may exist
  ReadRegStr $R1 HKLM SOFTWARE\Rime\Weasel "WeaselRoot"
  StrCmp $R1 "" call_uninstaller
  IfFileExists $R1\data\*.* 0 call_uninstaller
  CreateDirectory $TEMP\weasel-backup
  CopyFiles $R1\data\*.* $TEMP\weasel-backup

call_uninstaller:
  ExecWait '"$R1\WeaselServer.exe" /quit'
  ; Keep TSF profiles during upgrades so Windows does not add a default IME.
  ; Remove registry keys
  DeleteRegKey HKLM SOFTWARE\Rime
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\Weasel"
  ; don't redirect on 64 bit system for auto run setting
  ${If} ${IsNativeARM64}
    SetRegView 64
  ${ElseIf} ${IsNativeAMD64}
    SetRegView 64
  ${Endif}
  DeleteRegValue HKLM "Software\Microsoft\Windows\CurrentVersion\Run" "WeaselServer"
  ; recover back to 32bit view
  SetRegView 32
  ; Remove files and uninstaller
  Delete  "$R1\data\opencc\*.*"
  Delete  "$R1\data\*.*"
  Delete  "$R1\*.*"
  RMDir   "$R1\data\opencc"
  RMDir   "$R1\data"
  RMDir   "$R1"
  ; 老版本装在 Program Files\Rime 下，目录空了就把壳也收走
  RMDir   "$PROGRAMFILES64\Rime"
  RMDir   "$PROGRAMFILES\Rime"
  SetShellVarContext all
  Delete  "$SMPROGRAMS\$(DISPLAYNAME)\*.*"
  RMDir  "$SMPROGRAMS\$(DISPLAYNAME)"
  ; Prompt reboot
  SetRebootFlag true
  Sleep 800

done:
FunctionEnd

; Registry key to check for directory (so if you install again, it will
; overwrite the old one automatically)
InstallDirRegKey HKLM "Software\Rime\Weasel" "InstallDir"

; The stuff to install
Section "Weasel"

  SectionIn RO

  ; Write the new installation path into the registry
  ; redirect on 64 bit system
  ; HKLM SOFTWARE\WOW6432Node\Rime\Weasel "InstallDir" "$INSTDIR"
  WriteRegStr HKLM SOFTWARE\Rime\Weasel "InstallDir" "$INSTDIR"

  ; Reset INSTDIR for the new version
  StrCpy $INSTDIR "${WEASEL_ROOT}"

  ; 1.0.0.3 及更早版本装在 Program Files\keke\WinInOne(-<版本号>)，
  ; 装完把旧壳整套收走，避免残留两套程序与数据
  ${If} $INSTDIR != "$PROGRAMFILES64\keke"
  ${AndIf} $INSTDIR != "$PROGRAMFILES\keke"
    RMDir /r "$PROGRAMFILES64\keke"
    RMDir /r "$PROGRAMFILES\keke"
  ${EndIf}

  ; Do not launch the old server again after removing its dependencies.
  ${If} $0 != "Upgrade"
    IfFileExists "$INSTDIR\WeaselServer.exe" 0 +2
    ExecWait '"$INSTDIR\WeaselServer.exe" /quit'
  ${EndIf}

  SetOverwrite try
  ; Set output path to the installation directory.
  SetOutPath $INSTDIR

  IfFileExists $TEMP\weasel-backup\*.* 0 program_files
  CreateDirectory $INSTDIR\data
  CopyFiles $TEMP\weasel-backup\*.* $INSTDIR\data
  RMDir /r $TEMP\weasel-backup

program_files:
  File "LICENSE.txt"
  File "LICENSE-KeKeWubi.txt"
  File "README.txt"
  File "7-zip-license.txt"
  File "7z.dll"
  File "7z.exe"
  File "COPYING-curl.txt"
  File "curl.exe"
  File "curl-ca-bundle.crt"
  File "rime-install.bat"
  File "rime-install-config.bat"
  File "start_service.bat"
  File "stop_service.bat"
  File "weasel.dll"
  ${If} ${RunningX64}
    File "weaselx64.dll"
  ${EndIf}
  ${If} ${IsNativeARM64}
    File /nonfatal "weaselARM.dll"
    File /nonfatal "weaselARM64.dll"
    File /nonfatal "weaselARM64X.dll"
  ${EndIf}
  ; install x64 build for NativeARM64_WINDOWS11 and NativeAMD64_WINDOWS11
  ${If} ${AtLeastWin11} ; Windows 11 and above
    ${If} ${IsNativeARM64}
      File "WeaselDeployer.exe"
      File "WeaselServer.exe"
      File "rime.dll"
      File "WinSparkle.dll"
    ${ElseIf} ${IsNativeAMD64}
      File "WeaselDeployer.exe"
      File "WeaselServer.exe"
      File "rime.dll"
      File "WinSparkle.dll"
    ${Else}
      File "Win32\WeaselDeployer.exe"
      File "Win32\WeaselServer.exe"
      File "Win32\rime.dll"
      File "Win32\WinSparkle.dll"
    ${Endif}
  ; install x64 build for NativeAMD64_BELLOW_WINDOWS11
  ${Else} ; Windows 10 or bellow
    ${If} ${IsNativeAMD64}
      File "WeaselDeployer.exe"
      File "WeaselServer.exe"
      File "rime.dll"
      File "WinSparkle.dll"
    ${Else}
      File "Win32\WeaselDeployer.exe"
      File "Win32\WeaselServer.exe"
      File "Win32\rime.dll"
      File "Win32\WinSparkle.dll"
    ${Endif}
  ${Endif}

  File "WeaselSetup.exe"
  File "WeaselLanguageProfile.ps1"
  ; shared data files
  SetOutPath $INSTDIR\data
  ; 旧版本随包发过这两份补丁，升级时删掉，配置已经并进 default.yaml / weasel.yaml
  Delete "$INSTDIR\data\default.custom.yaml"
  Delete "$INSTDIR\data\weasel.custom.yaml"
  File "data\*.yaml"
  File /nonfatal "data\*.txt"
  File /nonfatal "data\*.gram"
  ; KeKeWubi 方案资源：lua 过滤器 / 分词词典 / 方案图标
  SetOutPath $INSTDIR\data\lua
  File /r "data\lua\*.*"
  SetOutPath $INSTDIR\data\keke_wubi_dict
  File /r "data\keke_wubi_dict\*.*"
  SetOutPath $INSTDIR\data\img
  File /r "data\img\*.*"
  ; 可可的维护脚本（配置更新 + 部署自检），都放安装目录
  SetOutPath $INSTDIR\data\tools
  File /r "data\tools\*.*"
  ; 用户配置目录只放配置更新脚本：update 是面向所有 Rime 移植版用户的通用玩法，
  ; 自检脚本属于安装版自己的东西，留在安装目录，不往 %APPDATA%\Rime 里塞
  CreateDirectory "$APPDATA\Rime\tools"
  ; 0.18.0.17 曾把自检脚本也复制到这里，升级时清掉旧副本
  Delete "$APPDATA\Rime\tools\check_build.bat"
  Delete "$APPDATA\Rime\tools\check_build.py"
  SetOutPath "$APPDATA\Rime\tools"
  File "data\tools\keke_wubi_update_Windows.bat"
  ; 用户配置目录里不该留任何上游方案。plum 的 rime-install（也就是「设置 - 获取
  ; 更多输入方案」那个入口）会把 朙月拼音 / 注音 / 倉頡五代 / 地球拼音 / 動態能力注音
  ; 等整包装进 %APPDATA%\Rime，之后「方案选单设定」和 Ctrl+` 选单就会列出一堆
  ; 用不上的方案。装可可时统一清掉，只保留 keke_ 开头的方案与词典。
  ; 用户目录可能被 RimeUserDir 改到别处，先按注册表取真实路径
  StrCpy $R4 "$APPDATA\Rime"
  ReadRegStr $R5 HKCU "Software\Rime\Weasel" "RimeUserDir"
  StrCmp $R5 "" keke_purge_dir_ready 0
  StrCpy $R4 $R5
  keke_purge_dir_ready:
  StrCpy $R2 "keke_"
  FindFirst $0 $1 "$R4\*.schema.yaml"
  keke_purge_schema:
    StrCmp $1 "" keke_purge_schema_done
    StrCpy $R3 $1 5
    StrCmp $R3 $R2 keke_purge_schema_next
      DetailPrint "清除用户目录里的上游方案: $1"
      Delete "$R4\$1"
    keke_purge_schema_next:
    FindNext $0 $1
    Goto keke_purge_schema
  keke_purge_schema_done:
  FindClose $0

  FindFirst $0 $1 "$R4\*.dict.yaml"
  keke_purge_dict:
    StrCmp $1 "" keke_purge_dict_done
    StrCpy $R3 $1 5
    StrCmp $R3 $R2 keke_purge_dict_next
      Delete "$R4\$1"
    keke_purge_dict_next:
    FindNext $0 $1
    Goto keke_purge_dict
  keke_purge_dict_done:
  FindClose $0

  ; 上游方案附带的散件，以及 plum 往 schema_list 里塞方案用的补丁文件
  Delete "$R4\essay.txt"
  Delete "$R4\pinyin.yaml"
  Delete "$R4\zhuyin.yaml"
  ; 勾选状态来自 schema_list，而空白的 default.custom.yaml 会把补丁整份盖掉，
  ; 所以这里直接写一份：三个五笔方案默认勾选。
  FileOpen $0 "$R4\default.custom.yaml" w
  FileWrite $0 "# 可可五笔：三个五笔方案默认勾选（安装时写入）$\r$\n"
  FileWrite $0 "patch:$\r$\n"
  FileWrite $0 "  schema_list:$\r$\n"
  FileWrite $0 "    - schema: keke_wubi_86$\r$\n"
  FileWrite $0 "    - schema: keke_wubi_98$\r$\n"
  FileWrite $0 "    - schema: keke_wubi_nc$\r$\n"
  FileClose $0
  ; 只清 build 里的配置副本，让部署重新合并；已编译的词典表留着，不触发重新编译
  Delete "$R4\build\*.yaml"
  ; opencc data files
  SetOutPath $INSTDIR\data\opencc
  File "data\opencc\*.json"
  File "data\opencc\*.ocd*"

  SetOutPath $INSTDIR

  ; test /T flag for zh_TW locale
  StrCpy $R2 "/i"
  ${GetParameters} $R0
  ClearErrors
  ${GetOptions} $R0 "/S" $R1
  IfErrors +2 0
  StrCpy $R2 "/s"
  ${GetOptions} $R0 "/T" $R1
  IfErrors +2 0
  StrCpy $R2 "/t"

  ExecWait '"$INSTDIR\WeaselSetup.exe" $R2'

  ; Write the uninstall keys for Windows
  WriteRegStr HKLM "${REG_UNINST_KEY}" "DisplayName" "$(DISPLAYNAME)"
  WriteRegStr HKLM "${REG_UNINST_KEY}" "DisplayIcon" '"$INSTDIR\WeaselServer.exe"'
  WriteRegStr HKLM "${REG_UNINST_KEY}" "DisplayVersion" "${WEASEL_VERSION}.${WEASEL_BUILD}"
  WriteRegStr HKLM "${REG_UNINST_KEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKLM "${REG_UNINST_KEY}" "Publisher" "苏轲"
  WriteRegStr HKLM "${REG_UNINST_KEY}" "URLInfoAbout" "https://keke.kim/"
  WriteRegStr HKLM "${REG_UNINST_KEY}" "HelpLink" "https://keke.kim/"
  WriteRegDWORD HKLM "${REG_UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${REG_UNINST_KEY}" "NoRepair" 1
  WriteUninstaller "$INSTDIR\uninstall.exe"

  ; run as user...
  IfSilent deploy_silently
  ExecWait "$INSTDIR\WeaselDeployer.exe /install"
  GoTo deploy_done

  deploy_silently:
  ExecWait "$INSTDIR\WeaselDeployer.exe /deploy"
  deploy_done:

  ; don't redirect on 64 bit system for auto run setting
  ${If} ${IsNativeARM64}
    SetRegView 64
  ${ElseIf} ${IsNativeAMD64}
    SetRegView 64
  ${Endif}
  ; Write autorun key
  WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Run" "WeaselServer" "$INSTDIR\WeaselServer.exe"
  ; Start WeaselServer
  Exec "$INSTDIR\WeaselServer.exe"

  ; 定制版固定关闭上游 WinSparkle 自动更新（检查更新已改为打开本仓库发行页）
  WriteRegStr HKCU "Software\Rime\Weasel\Updates" "CheckForUpdates" "0"

  ; Prompt reboot
  StrCmp $0 "Upgrade" 0 +2
  SetRebootFlag true

SectionEnd

; Optional section (can be disabled by the user)
Section "Start Menu Shortcuts"
  SetShellVarContext all
  CreateDirectory "$SMPROGRAMS\$(DISPLAYNAME)"
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORMANUAL).lnk" "$INSTDIR\README.txt"
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORSETTING).lnk" "$INSTDIR\WeaselDeployer.exe" "" "$SYSDIR\shell32.dll" 21
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORDICT).lnk" "$INSTDIR\WeaselDeployer.exe" "/dict" "$SYSDIR\shell32.dll" 6
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORSYNC).lnk" "$INSTDIR\WeaselDeployer.exe" "/sync" "$SYSDIR\shell32.dll" 26
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORDEPLOY).lnk" "$INSTDIR\WeaselDeployer.exe" "/deploy" "$SYSDIR\shell32.dll" 144
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORSERVER).lnk" "$INSTDIR\WeaselServer.exe" "" "$INSTDIR\WeaselServer.exe" 0
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORUSERFOLDER).lnk" "$INSTDIR\WeaselServer.exe" "/userdir" "$SYSDIR\shell32.dll" 126
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORAPPFOLDER).lnk" "$INSTDIR\WeaselServer.exe" "/weaseldir" "$SYSDIR\shell32.dll" 19
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORUPDATER).lnk" "$INSTDIR\WeaselServer.exe" "/update" "$SYSDIR\shell32.dll" 13
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORSETUP).lnk" "$INSTDIR\WeaselSetup.exe" "" "$SYSDIR\shell32.dll" 162
  CreateShortCut "$SMPROGRAMS\$(DISPLAYNAME)\$(LNKFORUNINSTALL).lnk" "$INSTDIR\uninstall.exe" "" "$INSTDIR\uninstall.exe" 0

SectionEnd

;--------------------------------

; Uninstaller

Section "Uninstall"

  ExecWait '"$INSTDIR\WeaselServer.exe" /quit'

  ExecWait '"$INSTDIR\WeaselSetup.exe" /u'

  ; Remove registry keys
  DeleteRegKey HKLM SOFTWARE\Rime
  DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\Weasel"
  ; don't redirect on 64 bit system for auto run setting
  ${If} ${IsNativeARM64}
    SetRegView 64
  ${ElseIf} ${IsNativeAMD64}
    SetRegView 64
  ${Endif}
  DeleteRegValue HKLM "Software\Microsoft\Windows\CurrentVersion\Run" "WeaselServer"

  ; Remove files and uninstaller
  SetOutPath $TEMP
  Delete  "$INSTDIR\data\opencc\*.*"
  RMDir /r "$INSTDIR\data\lua"
  RMDir /r "$INSTDIR\data\keke_wubi_dict"
  RMDir /r "$INSTDIR\data\img"
  RMDir /r "$INSTDIR\data\tools"
  Delete  "$INSTDIR\data\*.*"
  Delete  "$INSTDIR\*.*"
  RMDir  "$INSTDIR\data\opencc"
  RMDir  "$INSTDIR\data"
  RMDir  "$INSTDIR"
  RMDir  "$PROGRAMFILES64\keke"
  RMDir  "$PROGRAMFILES\keke"
  SetShellVarContext all
  Delete  "$SMPROGRAMS\$(DISPLAYNAME)\*.*"
  RMDir  "$SMPROGRAMS\$(DISPLAYNAME)"

  ; Prompt reboot
  SetRebootFlag true

SectionEnd
