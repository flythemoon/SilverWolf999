# 本地构建 · Local build

[English](#english) · [README](README.md)

这是源码构建说明。普通用户运行已构建的应用时，无需另外安装 ClamAV。构建脚本不联网，也不会在系统上安装服务。

## 获取源码

打开[项目 Releases](https://github.com/flythemoon/SilverWolf999/releases)，找到 v0.2.2，展开该版本下方的 **Assets（下载附件）**。

- `SilverWolf999-v0.2.2-Source-code.zip` 包含扫描器源码、构建脚本和界面素材。解压后，在包含 `build.sh` 的目录中运行下方命令。
- `clamav-1.4.7-Source-code.zip` 是单独提供的 ClamAV 1.4.7 引擎源码包。上游版本信息见 [ClamAV 1.4.7 发布页](https://github.com/Cisco-Talos/clamav/releases/tag/clamav-1.4.7)。

GitHub 自动生成的 `Source code (zip)` 和 `Source code (tar.gz)` 只包含对应标签下的仓库文件，不会打包另外上传的 Release 附件。

如果只想构建扫描器，直接按下面的步骤准备 macOS 通用版引擎即可。`build.sh` 不会编译 ClamAV。若要自行编译引擎，请参考 [ClamAV 官方构建说明](https://docs.clamav.net/manual/Development/build-installer-packages.html)，并将 `CLAMAV_PREFIX` 指向具有兼容目录结构的构建安装目录。该目录需包含 `include/` 下的头文件和 `lib/` 下的通用动态库，不能直接指向源码解压目录。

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

发布二进制前，请另行核实主题素材、病毒库、依赖和商标的分发条件。若按 [GPLv2 第 3(a) 款](https://opensource.org/license/gpl-2.0)随附源码，请对照实际发布的应用核对完整对应源码，包括适用的链接组件、修改及构建和安装脚本，并在同一发布页提供同等便利的下载方式。单独的 ClamAV 上游源码包未必覆盖所有依赖。[ClamAV 的 RAR 支持](https://docs.clamav.net/manual/Installing/Packages.html)涉及另行许可的 UnRAR 组件。

## English

These steps are for developers. The finished app bundles its engine and definitions. The build script neither downloads files nor installs a service.

### Getting the source

Find v0.2.2 on the [project Releases page](https://github.com/flythemoon/SilverWolf999/releases) and expand **Assets** under that release.

- `SilverWolf999-v0.2.2-Source-code.zip` contains the scanner source, build scripts and artwork. Extract it and run the commands above from the directory containing `build.sh`.
- `clamav-1.4.7-Source-code.zip` contains the ClamAV 1.4.7 engine source, provided separately. For upstream release information, see [ClamAV 1.4.7](https://github.com/Cisco-Talos/clamav/releases/tag/clamav-1.4.7).

GitHub automatically generates `Source code (zip)` and `Source code (tar.gz)` from the tagged repository files. These archives do not include separately uploaded release assets.

To build just the scanner, use the prebuilt macOS Universal engine described below. `build.sh` does not compile ClamAV. To build the engine yourself, see the [ClamAV package build instructions](https://docs.clamav.net/manual/Development/build-installer-packages.html). Set `CLAMAV_PREFIX` to a compatible installation tree with headers in `include/` and universal dynamic libraries in `lib/`. The extracted source directory alone will not work.

### Build requirements

1. Use a Mac with full Xcode selected. The project was built on Apple Silicon with the macOS 26.2 SDK and targets macOS 14.8 or later.
2. Obtain the official [ClamAV 1.4.7 macOS Universal package](https://www.clamav.net/downloads) and [verify its origin and signature](https://docs.clamav.net/manual/Installing.html). The build expects the official layout, library versions and run paths. It defaults to `/usr/local/clamav`. A prepared local copy also works.
3. Supply OpenSSL headers for the ClamAV C interface. The script checks the Homebrew include paths above. Otherwise set `OPENSSL_INCLUDE` to the directory containing `openssl/ssl.h`.
4. Supply official copies of `main.cvd`, `daily.cvd` and `bytecode.cvd`. Use a supported [FreshClam](https://docs.clamav.net/manual/Usage/SignatureManagement.html) to populate an empty directory if needed. Do not rename CLD files or repeatedly fetch full databases.

Run the commands above from the repository root. Only the initial FreshClam download needs a network connection. If you already have the three CVD files, point `CVD_DIR` to their directory and run `bash build.sh`. Override `CLAMAV_PREFIX` for a prepared engine tree with `include/` and `lib/`. The script prints the output path for an ad hoc signed universal app. It is not Developer ID signed or notarized.

The build includes the GIFs and portrait in `assets/` and falls back to system icons when files are missing. You can substitute artwork you have permission to use, keeping the filenames in `src/Artwork.swift`. The database date comes from your copy of `daily.cvd`.

Before distributing binaries, verify rights to the artwork, databases, dependencies and trademarks. If using [GPLv2 section 3(a)](https://opensource.org/license/gpl-2.0), check the complete corresponding source against the actual release, including applicable linked components, changes, and build and installation scripts. Offer equivalent access to that source on the same release page. The upstream ClamAV archive alone may not cover every dependency. [RAR support](https://docs.clamav.net/manual/Installing/Packages.html) uses separately licensed UnRAR components.
