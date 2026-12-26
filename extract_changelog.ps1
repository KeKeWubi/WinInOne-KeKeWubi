# 生成正式版 release 说明。
# 本仓库的版本号由 tag 决定（例如 v1.0.0.1），与上游 CHANGELOG 的版本号体系不同，
# 因此不再要求「tag 与 changelog 首条完全一致」，而是固定输出本版信息，
# 再附上 CHANGELOG 里最近一条上游记录，避免因版本号对不上而构建失败。

$tag = $env:GITHUB_REF -replace 'refs/tags/', ''
$tagVer = $tag -replace '^[vV]', ''
$changelogPath = Join-Path $PSScriptRoot "CHANGELOG.md"
$outputPath = Join-Path $PSScriptRoot "RELEASE_CHANGELOG.md"

$header = @(
  "# 可可五笔 Windows $tagVer",
  "",
  "安装包：``WinInOne-KeKeWubi-$tagVer-installer.exe``",
  "",
  "- 内置可可五笔 86 / 98 / 新世纪三套方案与配套词库、万能 Z、临时拼音；",
  "- 安装向导点完后自动部署，无需手动「重新部署」；",
  "- 支持 Windows 8.1 / 10 / 11；",
  "- 本定制版不接入上游自动更新，托盘「检查新版本」打开本仓库发行页。",
  "",
  "## 上游改动（摘自 CHANGELOG.md 最近一条）",
  ""
)

$body = @()
$found = $false
foreach ($line in (Get-Content $changelogPath)) {
  if ($line -match '<a name="(.*)"></a>') {
    if ($found) { break }
    $found = $true
    continue
  }
  if ($found) { $body += $line }
}
if (-not $found) { $body = @("（CHANGELOG.md 中未找到版本段落）") }

($header + $body) | Set-Content -Path $outputPath -Encoding utf8
Write-Output "release notes written for ${tagVer}"
