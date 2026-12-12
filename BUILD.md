# 本地构建 · Local build

[English](#english) · [README](README.md)

这是源码构建说明。普通用户运行已构建的应用时，无需另外安装 ClamAV。构建脚本不联网，也不会在系统上安装服务。

## 构建环境

1. 使用 Mac 和完整版 Xcode，选择可用的开发者目录。本项目在 Apple Silicon 和 macOS 26.2 SDK 上构建，最低运行版本为 macOS 14.8。
2. 从 [ClamAV 官方下载页](https://www.clamav.net/downloads) 获取 1.4.7 macOS Universal 包，按[官方说明](https://docs.clamav.net/manual/Installing.html)核对来源和签名。脚本使用官方包的目录结构、动态库版本和加载路径。默认查找 `/usr/local/clamav`。也可指定已准备好的本地副本，不要求在系统目录安装。
3. 准备 OpenSSL 开发头文件。脚本优先查找 `/opt/homebrew/opt/openssl/include` 和 `/usr/local/opt/openssl/include`。其他目录请设置 `OPENSSL_INCLUDE`，使其下能找到 `openssl/ssl.h`。这是编译 ClamAV 接口的依赖。
4. 准备可信的官方 `main.cvd`、`daily.cvd`、`bytecode.cvd`。可使用[官方 FreshClam](https://docs.clamav.net/manual/Usage/SignatureManagement.html)向一个**空目录**执行一次下载。已有的增量库可能是 CLD 格式，请勿直接改扩展名。请使用官方仍支持的更新工具，不要循环全量下载。

下例适用于已准备好官方工具、头文件并在仓库根目录操作的情况。如已有三份 CVD，直接设置 `CVD_DIR` 并执行最后一行即可。仅 FreshClam 下载步骤需要网络。

```bash
export CLAMAV_PREFIX=/usr/local/clamav
export CVD_DIR="$PWD/database"
mkdir -p "$CVD_DIR" local
printf '%s\n' 'DatabaseMirror database.clamav.net' "DatabaseDirectory $CVD_DIR" > local/freshclam.conf
"$CLAMAV_PREFIX/bin/freshclam" --config-file="$PWD/local/freshclam.conf"
bash build.sh
```

构建成功后，终端会打印 `dist/wolf.*/银狼999扫描器-v0.2.2.app` 的完整路径。脚本分别编译 Apple Silicon、Intel 版本，合并为通用二进制并进行本机临时签名。该签名不等同于 Developer ID 签名或 Apple 公证。

## 本地主题与分发

默认打包 `assets/` 内的角色 GIF 和头像，素材缺失时使用系统图标。可用自己有权使用的图片替换，文件名见 `src/Artwork.swift`。自行构建时，日常病毒库日期取决于你使用的 `daily.cvd`。

发布二进制前，请另行核实主题素材、病毒库、依赖和商标的分发条件。按照 [GPLv2 第 3 条](https://opensource.org/license/gpl-2.0)安排对应源码，包含适用的链接组件和构建脚本。注意 [ClamAV 的 RAR 支持](https://docs.clamav.net/manual/Installing/Packages.html)涉及另行许可的 UnRAR 组件。源代码仓库本身不包含这些依赖的完整对应源码。

## English

These steps are for developers. The finished app bundles its engine and definitions. The build script neither downloads files nor installs a service.

1. Use a Mac with full Xcode selected. The project was built on Apple Silicon with the macOS 26.2 SDK and targets macOS 14.8 or later.
2. Obtain the official [ClamAV 1.4.7 macOS Universal package](https://www.clamav.net/downloads) and [verify its origin and signature](https://docs.clamav.net/manual/Installing.html). The build expects the official layout, library versions and run paths. It defaults to `/usr/local/clamav`. A prepared local copy also works.
3. Supply OpenSSL headers for the ClamAV C interface. The script checks the Homebrew include paths above. Otherwise set `OPENSSL_INCLUDE` to the directory containing `openssl/ssl.h`.
4. Supply official copies of `main.cvd`, `daily.cvd` and `bytecode.cvd`. Use a supported [FreshClam](https://docs.clamav.net/manual/Usage/SignatureManagement.html) to populate an empty directory if needed. Do not rename CLD files or repeatedly fetch full databases.

Run the commands above from the repository root. Only the initial FreshClam download needs a network connection. If you already have the three CVD files, point `CVD_DIR` to their directory and run `bash build.sh`. Override `CLAMAV_PREFIX` for a prepared engine tree with `include/` and `lib/`. The script prints the output path for an ad hoc signed universal app. It is not Developer ID signed or notarized.

The build includes the GIFs and portrait in `assets/` and falls back to system icons when files are missing. You can substitute artwork you have permission to use, keeping the filenames in `src/Artwork.swift`. The database date comes from your copy of `daily.cvd`.

Before distributing binaries, verify rights to the artwork, databases, dependencies and trademarks. Make corresponding source available under [GPLv2 section 3](https://opensource.org/license/gpl-2.0), including applicable linked components and build scripts. [RAR support](https://docs.clamav.net/manual/Installing/Packages.html) uses separately licensed UnRAR components. This source tree does not include the complete corresponding source for those dependencies.
