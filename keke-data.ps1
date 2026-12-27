<#
  把小狼毫自带的数据（rime prelude：default / symbols / key_bindings / punctuation / essay）
  与可可五笔配置合成到 output\data，供 makensis 打进安装包。

  用法：
    build.bat data          # 先由上游脚本拉好 prelude 与 opencc
    .\keke-data.ps1         # 再叠加可可配置（默认按 keke-data.lock 里锁定的 commit）
    .\keke-data.ps1 -Ref <sha|branch>   # 临时试另一个版本
#>
[CmdletBinding()]
param(
    [string]$Ref,
    [string]$Repo = 'https://github.com/KeKeWubi/Rime-KeKeWubi.git'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $root
try {
    if (-not (Test-Path 'output\data')) {
        throw 'output\data 不存在：请先运行 build.bat data'
    }

    if (-not $Ref) {
        $lock = Get-Content (Join-Path $root 'keke-data.lock') -Raw
        $m = [regex]::Match($lock, 'commit\s*=\s*([0-9a-f]{7,40})')
        if (-not $m.Success) { throw 'keke-data.lock 中未找到 commit=<sha>' }
        $Ref = $m.Groups[1].Value
    }

    $tmp = Join-Path $root 'keke-src'
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    git clone --quiet $Repo $tmp
    if ($LASTEXITCODE -ne 0) { throw "克隆 $Repo 失败" }
    git -C $tmp checkout --quiet $Ref
    if ($LASTEXITCODE -ne 0) { throw "检出 $Ref 失败" }
    $sha = (git -C $tmp rev-parse HEAD).Trim()
    Write-Host "KeKeWubi 配置版本: $sha"

    $data = Join-Path $root 'output\data'

    # 1) 清掉上游随包的其它方案与词典：白名单保留可可自己的，别按名字逐个猜
    #    （上游随包方案名会随版本变，出现过「動態能力注音」「全拼」这类漏网的）
    Get-ChildItem $data -Filter '*.schema.yaml' -File |
        Where-Object { $_.Name -notlike 'keke_wubi_*' } | Remove-Item -Force
    Get-ChildItem $data -Filter '*.dict.yaml' -File |
        Where-Object { $_.Name -notlike 'keke_wubi_*' } | Remove-Item -Force
    # custom 补丁一律先清空，可可自己的在下一步从配置仓库铺回来
    Get-ChildItem $data -Filter '*.custom.yaml' -File | Remove-Item -Force

    # 2) 铺可可配置：根目录 yaml + 三个子目录 + 更新脚本
    Copy-Item (Join-Path $tmp '*.yaml') $data -Force
    foreach ($dir in 'lua', 'keke_wubi_dict', 'img') {
        $src = Join-Path $tmp $dir
        if (Test-Path $src) {
            Copy-Item $src $data -Recurse -Force
        } else {
            throw "可可仓库缺少 $dir 目录"
        }
    }
    # tools 只随包发配置更新脚本；仓库里其余构建/维护脚本对安装用户没用
    $tools = Join-Path $data 'tools'
    New-Item -ItemType Directory -Force -Path $tools | Out-Null
    $updater = Join-Path $tmp 'tools\keke_wubi_update_Windows.bat'
    if (-not (Test-Path $updater)) {
        throw '可可仓库缺少 tools\keke_wubi_update_Windows.bat'
    }
    Copy-Item $updater $tools -Force

    # 3) 用合并好的基础配置盖掉上游的两份 yaml
    #    原因：Rime 的 auto-patch 只会取一份 *.custom.yaml（用户目录优先），
    #    WeaselDeployer 首次部署会在用户目录建空的 default.custom.yaml /
    #    weasel.custom.yaml，那个空文件会把共享目录的补丁整个盖掉，结果就是
    #    schema_list、快捷键、候选窗配色全都不生效。所以补丁直接写进基础配置。
    foreach ($name in 'default', 'weasel') {
        $target = Join-Path $data "$name.yaml"
        if (-not (Test-Path $target)) { throw "缺少基础配置 $name.yaml" }
    }
    Copy-Item (Join-Path $PSScriptRoot 'keke-config\default.yaml') $data -Force
    # custom 补丁不再随包发出，补丁内容已经在上面两份基础配置里
    foreach ($name in 'default', 'weasel', 'squirrel') {
        Remove-Item (Join-Path $data "$name.custom.yaml") -ErrorAction SilentlyContinue
    }

    # 4) MIT 声明随包分发（Weasel 本身是 GPLv3，两份许可各归各）
    Copy-Item (Join-Path $tmp 'LICENSE') (Join-Path $root 'output\LICENSE-KeKeWubi.txt') -Force

    # 5) 自检：方案、词典、lua、图标都得在
    $must = @(
        'default.yaml',
        'weasel.yaml',
        'keke_wubi_86.schema.yaml',
        'keke_wubi_98.schema.yaml',
        'keke_wubi_nc.schema.yaml',
        'keke_wubi_dict\keke_wubi_86_system.dict.yaml',
        'lua\keke_wubi_charset_filter.lua',
        'img\zh.ico',
        'tools\keke_wubi_update_Windows.bat',
        'LICENSE-KeKeWubi.txt'
    )
    $missing = @()
    foreach ($f in $must) {
        $path = if ($f -eq 'LICENSE-KeKeWubi.txt') { Join-Path $root 'output\LICENSE-KeKeWubi.txt' } else { Join-Path $data $f }
        if (-not (Test-Path $path)) { $missing += $f }
    }
    if ($missing.Count -gt 0) {
        throw ("打包自检失败，缺少: " + ($missing -join ', '))
    }

    # 方案清单必须只剩可可自己的，混进别的说明白名单没生效
    $schemas = @(Get-ChildItem $data -Filter '*.schema.yaml' -File |
                 Select-Object -ExpandProperty Name)
    $stray = @($schemas | Where-Object { $_ -notlike 'keke_wubi_*' })
    if ($stray.Count -gt 0) {
        throw ("打包后仍有非可可方案: " + ($stray -join ', '))
    }
    Write-Host ("方案清单: " + ($schemas -join ', '))

    # tools 里只留配置更新脚本，别的构建脚本不进安装包
    $toolFiles = @(Get-ChildItem (Join-Path $data 'tools') -File |
                   Select-Object -ExpandProperty Name)
    if ($toolFiles.Count -ne 1 -or
        $toolFiles[0] -ne 'keke_wubi_update_Windows.bat') {
        throw ("data\tools 只应该有 keke_wubi_update_Windows.bat，实际: " + ($toolFiles -join ', '))
    }

    # 补丁必须已经合进基础配置，否则装完界面和方案列表都会是默认值
    $weaselBase = Get-Content (Join-Path $data 'weasel.yaml') -Raw
    if ($weaselBase -notmatch 'KeKeKnight') {
        throw 'weasel.yaml 里没有配色补丁（合并失败）'
    }
    $defaultBase = Get-Content (Join-Path $data 'default.yaml') -Raw
    if ($defaultBase -notmatch 'keke_wubi_86') {
        throw 'default.yaml 里没有 schema_list（合并失败）'
    }
    if (Test-Path (Join-Path $data 'default.custom.yaml')) {
        throw '包里不该再有 default.custom.yaml'
    }
    Write-Host '基础配置已就位（配色 + schema_list 写在 yaml 本体里）'
    Write-Host '可可配置已合并到 output\data，自检通过'
}
finally {
    Pop-Location
}
