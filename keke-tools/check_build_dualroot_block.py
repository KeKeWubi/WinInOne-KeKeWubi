# ==== 安装版双根支持（由 WinInOne-KeKeWubi 打包时注入；配置仓库原脚本一字不改）====
# 安装版布局：方案 / lua / 词库都在 <安装目录>\data，编译产物 build\ 在用户目录
# %APPDATA%\Rime\build。所以先按注册表 WeaselRoot 校正 ROOT（应对脚本被放在
# %APPDATA%\Rime\tools 的情况），再让 BUILD 回退到用户目录。
if not os.path.isdir(os.path.join(ROOT, "keke_wubi_dict")):
    try:
        import winreg
        with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\Rime\Weasel") as _key:
            _root = winreg.QueryValueEx(_key, "WeaselRoot")[0]
        if _root and os.path.isdir(os.path.join(_root, "keke_wubi_dict")):
            ROOT = _root
    except Exception:
        pass
BUILD = os.path.join(ROOT, "build")
if not os.path.isdir(BUILD):
    _ud = os.environ.get("APPDATA") or ""
    if _ud and os.path.isdir(os.path.join(_ud, "Rime", "build")):
        BUILD = os.path.join(_ud, "Rime", "build")
# ==== 双根支持结束 ====
