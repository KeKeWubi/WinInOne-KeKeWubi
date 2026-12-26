# Code signing policy

Free code signing provided by [SignPath.io](https://signpath.io), certificate by
[SignPath Foundation](https://signpath.org).

This policy covers the Windows binaries that the **可可五笔 / KeKeWubi** project
publishes for **WinInOne-KeKeWubi** (this repository) on its GitHub Releases page.

## What is signed

Only files built by this repository's own GitHub Actions workflow from the source
in this repository are signed:

| File | Built from |
| --- | --- |
| `WeaselServer.exe` | `WeaselServer/` |
| `weasel.dll`, `weaselx64.dll` (TSF) | `WeaselTSF/` |
| `WeaselDeployer.exe` | `WeaselDeployer/` |
| `WeaselSetup.exe` | `WeaselSetup/` |
| `rime.dll` | `librime` submodule, pinned by this repository and built in the same CI run |
| `WinInOne-KeKeWubi-<version>-installer.exe` | `output/install.nsi` (NSIS) |

Inner binaries are signed **before** the installer is packed, and the installer
itself is signed afterwards, so every level of the package carries a signature.

Not signed, because they are shipped as prebuilt third-party binaries:
`7z.exe`, `7z.dll`, `curl.exe`, `WinSparkle.dll`. Data files are not signed
either: the Rime configuration and dictionaries from
[`KeKeWubi/Rime-KeKeWubi`](https://github.com/KeKeWubi/Rime-KeKeWubi), and the
fonts and other resources bundled with them.

## Who signs

Signing is performed by SignPath.io; the private key is generated and kept in
SignPath's Hardware Security Module and is never available to this project. The
certificate is issued to SignPath Foundation, so the publisher shown in the
Windows UAC prompt is **SignPath Foundation**, which vouches that the binary was
built from this repository's source by the CI workflow below.

The "Publisher" shown in *Settings → Apps → Installed apps* is not the signer: it
is the `Publisher` value written by the installer into the uninstall registry key,
and remains **苏轲** / KeKeWubi.

## Build and signing process

1. A commit lands on `master`, or a release tag is pushed.
2. GitHub Actions (`.github/workflows/ci.yml`) builds the binaries on a
   GitHub-hosted Windows runner from that commit.
3. The signing request is submitted to SignPath with origin verification: the
   artifact must have been produced by a trusted build of this repository, from
   a commit that is reachable in this repository's history.
4. Every signing request is approved manually by a maintainer before the
   signature is produced.
5. The signed installer is uploaded to the GitHub Release; unsigned builds may
   continue to be produced for testing, but are not published as releases.

## Team roles and accounts

This project is currently maintained by a single person, so the roles below are
held by the same account; each signing request still requires an explicit manual
approval step.

| Role | Who | Responsibility |
| --- | --- | --- |
| Committer | 苏轲 ([@KeKeWubi](https://github.com/KeKeWubi)) | merges code, triggers builds |
| Reviewer | 苏轲 | reviews changes before they reach `master` |
| Approver | 苏轲 | approves or rejects each SignPath signing request |

All accounts used for the above have multi-factor authentication enabled on
GitHub. If further maintainers join, roles are separated and this table is
updated in the same pull request.

## What a signature means

- The file has not been modified after it was signed.
- The file was built from this repository's source by the build pipeline above,
  and SignPath Foundation vouches for that link.

## What a signature does not mean

- It is not a security audit, nor a statement of fitness for any purpose.
- It does not cover the behaviour of Rime, librime, or any upstream component.
- It does not make the software "official Rime" — this is an independent
  derivative distribution.

## Verifying a download

```powershell
Get-AuthenticodeSignature .\WinInOne-KeKeWubi-*-installer.exe | Format-List *
```

or

```cmd
signtool verify /pa /v WinInOne-KeKeWubi-<version>-installer.exe
```

A valid file reports signer **SignPath Foundation** and a timestamp. Each release
also publishes the SHA-256 of its assets; compare it before running the installer.

---

## 中文摘要

本项目的 Windows 安装包与随包程序由 SignPath.io 免费签名，证书由 SignPath
Foundation 签发。签名只表示“该文件由本仓库的 CI 从本仓库源码构建，且签名后未被
改动”，不代表安全审计，也不代表与上游 Rime 项目有隶属关系。

- UAC 弹窗中的“发布者”是 **SignPath Foundation**；
- “应用和功能”列表里的“发布者”是安装包写入注册表的 **苏轲**，两者来源不同；
- 每个签名请求都需要维护者手动批准，相关账号均已开启两步验证。
