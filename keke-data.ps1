<#
  把小狼毫自带的数据（rime prelude：default / symbols / key_bindings / punctuation / essay）
  与可可五笔配置合成到 output\data，供 makensis 打进安装包。

  用法：
    build.bat data          # 先由上游脚本拉好 prelude（opencc 词表本脚本会删掉）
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
    # 必须强制按原始字节检出：Windows 上 git 默认 core.autocrlf=true，会把 *.dict.yaml
    # 当文本转成 CRLF。词库字节一变，lua/keke_fuzzy_z_*.idx 头部那串「三本词库全字节
    # 哈希」的签名立刻失配，运行时整份索引被弃用 —— 结果就是 ` 引导的生僻字首码不出
    # （只剩三码起的普通补全），万能 Z 退化成全表扫描（按一个键几百毫秒）。
    git -c core.autocrlf=false clone --quiet $Repo $tmp
    if ($LASTEXITCODE -ne 0) { throw "克隆 $Repo 失败" }
    git -C $tmp -c core.autocrlf=false checkout --quiet -f $Ref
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
    # 上游 prelude 里对可可没有任何引用的三份：
    #   pinyin.yaml、zhuyin.yaml —— 分别只被 luna_pinyin、bopomofo 方案 __include，
    #     那两个方案上面已经删掉，这两份就成了死文件；
    #   essay.txt（5.9 MB）—— 只在词典写 use_preset_vocabulary: true 时才被
    #     dict_compiler 读进词库，可可九本词典全是 false。
    # 删掉它们 data 才干净，安装包也小一截。
    foreach ($f in 'essay.txt', 'pinyin.yaml', 'zhuyin.yaml') {
        Remove-Item (Join-Path $data $f) -Force -ErrorAction SilentlyContinue
    }
    # opencc 是上游给「簡繁轉換」用的词表。librime 里只有 gear/simplifier.cc 会读它，
    # 可可的四个方案都没有 simplifier 过滤器，这份数据用不上，连目录一起删。
    Remove-Item (Join-Path $data 'opencc') -Recurse -Force -ErrorAction SilentlyContinue

    # 2) 铺可可配置：整树照搬（黑名单式）。仓库以后新增任何文件或目录都会自动进包，
    #    不再需要在这里逐个列目录名。
    #    只排除不进安装包的：授权文件、说明文档、git 元数据与 CI 目录、作者侧脚本目录
    #    （tools 在下面单独挑用户会双击的那几个）
    $skipTop = @('.git', '.gitattributes', '.gitignore', '.github',
                 'LICENSE', 'README.md', 'tools')
    Get-ChildItem $tmp -Force | Where-Object { $skipTop -notcontains $_.Name } |
        ForEach-Object {
            if ($_.PSIsContainer) {
                Copy-Item $_.FullName $data -Recurse -Force
            } else {
                Copy-Item $_.FullName $data -Force
            }
        }
    foreach ($dir in 'lua', 'keke_wubi_dict', 'img') {
        if (-not (Test-Path (Join-Path $data $dir))) {
            throw "可可仓库缺少 $dir 目录"
        }
    }
    # tools 只随包发用户会双击的脚本：配置更新 + 部署自检
    $tools = Join-Path $data 'tools'
    New-Item -ItemType Directory -Force -Path $tools | Out-Null
    $updater = Join-Path $tmp 'tools\keke_wubi_update_Windows.bat'
    if (-not (Test-Path $updater)) {
        throw '可可仓库缺少 tools\keke_wubi_update_Windows.bat'
    }
    Copy-Item $updater $tools -Force

    # 自检脚本：.bat 原样照搬（它自带 py/python/python3 探测，且 cd 到 data 后跑 tools\check_build.py）
    # .py 不能原样搬：安装版的 build\ 在 %APPDATA%\Rime，lua\ 与词库在安装目录 data，
    # 而原脚本假设两者都在同一个 ROOT 下。配置仓库的脚本面向所有 Rime 用户，不能改它，
    # 所以这里读原文件、只替换 BUILD 那一行为双根解析，再落进 data\tools。
    $checkBat = Join-Path $tmp 'tools\check_build.bat'
    if (-not (Test-Path $checkBat)) { throw '可可仓库缺少 tools\check_build.bat' }
    Copy-Item $checkBat $tools -Force

    $checkPySrc = Join-Path $tmp 'tools\check_build.py'
    if (-not (Test-Path $checkPySrc)) { throw '可可仓库缺少 tools\check_build.py' }
    $marker = 'BUILD = os.path.join(ROOT, "build")'
    $block = Get-Content (Join-Path $PSScriptRoot 'keke-tools\check_build_dualroot_block.py') -Raw
    $py = Get-Content $checkPySrc -Raw
    if (-not $py.Contains($marker)) {
        throw ("tools\check_build.py 里找不到 BUILD 那一行（$marker），上游改过结构，双根注入要重新适配")
    }
    $py = $py.Replace($marker, $block.TrimEnd([char[]]"`r`n"))
    if ($py -notmatch '双根支持结束') {
        throw '双根代码注入失败（生成结果里没有结束标记）'
    }
    Set-Content -Path (Join-Path $tools 'check_build.py') -Value $py -Encoding utf8 -NoNewline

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
        'lua\keke_fuzzy_z_86.idx',
        'img\zh.ico',
        'tools\keke_wubi_update_Windows.bat',
        'tools\check_build.bat',
        'tools\check_build.py',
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

    # 上面那几份无用文件必须真的没了，否则说明清理没生效
    $junk = @()
    foreach ($f in 'essay.txt', 'pinyin.yaml', 'zhuyin.yaml',
                   'README.md', 'LICENSE', '.gitattributes') {
        if (Test-Path (Join-Path $data $f)) { $junk += $f }
    }
    if (Test-Path (Join-Path $data 'opencc')) { $junk += 'opencc' }
    if ($junk.Count -gt 0) {
        throw ("data 里仍有对可可无用的文件: " + ($junk -join ', '))
    }
    Write-Host '已清掉 essay.txt / pinyin.yaml / zhuyin.yaml / opencc；README/LICENSE/.gitattributes 未随包'

    # tools 里只留用户会双击的脚本：配置更新 + 部署自检，别的构建脚本不进安装包
    $wantTools = @('check_build.bat', 'check_build.py', 'keke_wubi_update_Windows.bat')
    $toolFiles = @(Get-ChildItem (Join-Path $data 'tools') -File |
                   Select-Object -ExpandProperty Name | Sort-Object)
    if (($toolFiles -join ',') -ne ($wantTools -join ',')) {
        throw ("data\tools 只应该有 " + ($wantTools -join ', ') + "，实际: " + ($toolFiles -join ', '))
    }
    Write-Host ("data\tools: " + ($toolFiles -join ', '))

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

    # 6) 字节级自检：词库不许出现 CR，三个 idx 的签名必须与词库字节算出来的一致。
    #    这两条一旦不成立，装上就是「` 引导的生僻字首码不出 + 输入明显变慢」，
    #    而部署本身不会报错，所以必须在打包阶段卡住。
    if (-not ('KkezCheck' -as [type])) {
        Add-Type -TypeDefinition @'
public static class KkezCheck {
    const ulong MASK = 0xFFFFFFFFUL;
    static ulong Step(ulong h, ulong w) { return ((h * 131UL + w) & MASK); }

    public static ulong HashFile(ulong h, string path) {
        byte[] b = System.IO.File.ReadAllBytes(path);
        h = Step(h, (ulong)b.Length);
        int n = b.Length / 4;
        for (int i = 0; i < n; i++) {
            int o = i * 4;
            uint w = (uint)(b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24));
            h = Step(h, (ulong)w);
        }
        int rest = b.Length - n * 4;
        if (rest > 0) {
            byte[] tail = new byte[4];
            System.Array.Copy(b, n * 4, tail, 0, rest);
            uint w2 = (uint)(tail[0] | (tail[1] << 8) | (tail[2] << 16) | (tail[3] << 24));
            h = Step(h, (ulong)w2);
        }
        return h;
    }

    public static bool HasCR(string path) {
        byte[] b = System.IO.File.ReadAllBytes(path);
        for (int i = 0; i < b.Length; i++) { if (b[i] == 13) return true; }
        return false;
    }

    public static string VerifyIdx(string idxPath, string dictDir, string ver) {
        if (!System.IO.File.Exists(idxPath)) return "索引文件不存在";
        byte[] head = new byte[24];
        using (System.IO.FileStream fs = System.IO.File.OpenRead(idxPath)) {
            if (fs.Read(head, 0, 24) != 24) return "索引文件太短";
        }
        if (head[0] != 75 || head[1] != 75 || head[2] != 69 || head[3] != 90) return "索引文件头不是 KKEZ";
        uint n = (uint)(head[8] | (head[9] << 8) | (head[10] << 16) | (head[11] << 24));
        uint sig = (uint)(head[12] | (head[13] << 8) | (head[14] << 16) | (head[15] << 24));
        string[] tiers = new string[] { "common", "system", "rare" };
        ulong calc = 0;
        for (int i = 0; i < tiers.Length; i++) {
            string p = System.IO.Path.Combine(dictDir, "keke_wubi_" + ver + "_" + tiers[i] + ".dict.yaml");
            if (!System.IO.File.Exists(p)) return "缺词库 keke_wubi_" + ver + "_" + tiers[i];
            calc = HashFile(calc, p);
        }
        uint got = (uint)(calc ^ n);
        if (got != sig) return "签名失配：词库字节与索引不是同一份（多半是换行被转成了 CRLF）";
        return "OK " + n.ToString();
    }
}
'@
    }
    $dictDir = Join-Path $data 'keke_wubi_dict'
    $bad = @()
    foreach ($v in @('86', '98', 'nc')) {
        foreach ($t in @('common', 'system', 'rare')) {
            $p = Join-Path $dictDir ("keke_wubi_{0}_{1}.dict.yaml" -f $v, $t)
            if (-not (Test-Path $p)) { throw ("缺词库: " + $p) }
            if ([KkezCheck]::HasCR($p)) {
                $bad += ("keke_wubi_{0}_{1}.dict.yaml 含 CR（被转成了 CRLF）" -f $v, $t)
            }
        }
        $idxPath = Join-Path $data ("lua\keke_fuzzy_z_{0}.idx" -f $v)
        $r = [KkezCheck]::VerifyIdx($idxPath, $dictDir, $v)
        if ($r.StartsWith('OK')) {
            Write-Host ("keke_fuzzy_z_{0}.idx 与词库字节一致（{1} 条）" -f $v, ($r -split ' ')[1])
        } else {
            $bad += (("keke_fuzzy_z_{0}.idx: " -f $v) + $r)
        }
    }
    if ($bad.Count -gt 0) {
        throw ("字节级自检失败（这样装上去会「生僻字首码不出 + 输入变慢」）：`n  " + ($bad -join "`n  "))
    }

    # 7) 打出 data 的体积构成，方便发现「该死删的没删掉」这类体积异常
    $total = (Get-ChildItem $data -Recurse -File | Measure-Object Length -Sum).Sum
    Write-Host ("data 合计: {0:N0} 字节" -f $total)
    Get-ChildItem $data | ForEach-Object {
        if ($_.PSIsContainer) {
            $s = (Get-ChildItem $_.FullName -Recurse -File | Measure-Object Length -Sum).Sum
        } else {
            $s = $_.Length
        }
        Write-Host ("  {0,-20} {1,12:N0}" -f $_.Name, $s)
    }

    Write-Host '可可配置已合并到 output\data，自检通过'
}
finally {
    Pop-Location
}
