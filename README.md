# 银狼999扫描器 · Silver Wolf 999 Scanner

[English](#english) **← Switch to English**

请在使用软件前阅读本文档。

系统要求macOS 14.8或以上，搭载Apple Silicon 或 Intel。<br>
软件使用Swift语言编写，目前仅支持macOS，后续可能会移植至其他操作系统平台。

让银狼LV.999看看你的电脑有没有问题？这是一款基于 ClamAV 1.4.7 的 macOS 本地文件扫描器。扫描器不会删除、修改或隔离被扫描的文件。（即使发现威胁）

[构建指南](BUILD.md) · [软件许可](LICENSE) · [反馈问题](https://github.com/flythemoon/SilverWolf999/issues)

> **源码与下载**　打开 [Releases](https://github.com/flythemoon/SilverWolf999/releases) 中的 v0.2.2，展开 **Assets（下载附件）**。直接使用请下载 `SilverWolf999-v0.2.2-macOS-Universal.zip`，无需另装 ClamAV 或病毒库。
>
> 如需扫描器源码，任选 GitHub 自动生成的 `Source code (zip)` 或 `Source code (tar.gz)` 即可。ClamAV 1.4.7 引擎源码在同一页面单独提供，文件名为 `clamav-1.4.7-Source-code.zip`。自行构建时，请按[构建指南](BUILD.md)准备编译好的引擎和官方病毒库。[assets](assets/) 中的四张角色 GIF 和一张头像会打包进应用，缺少相应素材时使用系统图标。

## 使用方法

从[Releases](https://github.com/flythemoon/SilverWolf999/releases)下载并解压后，或者按[构建指南](BUILD.md)生成应用后，双击打开。（若有需要可以将程序移动至「应用程序」文件夹。软件无需安装可直接使用。）

[Releases](https://github.com/flythemoon/SilverWolf999/releases)内提供的ClamAV源码（clamav-1.4.7-Source-code.zip）是根据ClamAV所使用的GPL-2.0许可要求提供的，如果你不需要从源代码构建此软件，则无需下载。直接使用已经编译好的程序即可。

此软件未经过Apple公证，若提示此软件无法打开，请临时忽略 Mac 安全性设置以打开这个 App，详情可阅读：[Apple 官方说明](https://support.apple.com/zh-cn/102445#openanyway)。

底栏可以切换中文和英文，语言选择只在本次运行中保留。

![主页](screenshots/mainpage_cn.png)

| 扫描方式 | 范围 |
| --- | --- |
| 快速扫描 | 下载目录以及用户和系统的常见启动项目录 |
| 全盘扫描 | 启动盘上可读取的文件，跳过外接卷、符号链接和部分系统或虚拟目录 |
| 自定义扫描 | 自选文件、文件夹或外接磁盘，可多选。扫描符号链接所指内容时，请直接选中目标文件或文件夹 |

<br>

![主页](screenshots/notfound_cn.png)

**扫描结果**　银狼999扫描器会列出所有扫描到的威胁，没有威胁时则不会显示。如果内容无法访问或没有访问权限，软件会自动跳过扫描，请确认你已给出所需必要的文件访问权限，或使用自定义扫描。

![主页](screenshots/found_cn.png)

**处理威胁**
银狼999扫描器不会自动处理威胁，请点击发现威胁旁边的文件夹图标，或通过银狼999扫描器给出的地址前往对应文件夹删除相关文件。

**扫描限制**　扫描器会尝试解包并检查受支持的压缩格式。文件权限、加密、大小、嵌套深度、超时或不支持的格式都可能影响结果。请查看“跳过或未完成”列表。没有检测到威胁不代表所有内容都已检查，也不保证安全。

**病毒库和更新**　病毒库在构建时打包，底栏显示日常库的日期。应用不自动更新，旧库可能漏检新威胁。在“关于”中点击[项目地址](https://github.com/flythemoon/SilverWolf999)可手动查看版本。查看项目页面不会更新本机的应用或病毒库。


## 退出软件和卸载软件（还有一个小彩蛋）
正常情况下软件不会释放残留或其他文件，若要卸载软件请直接将软件拖入废纸篓。
关闭软件时会清理临时文件，详情请查看[隐私与使用说明](#隐私与使用说明)。<br>
虽然但是，在退出软件时银狼LV.999会挽留你！
![主页](screenshots/quit_cn.png)



## 隐私与使用说明

- 扫描在本机完成。应用不上传文件、路径或扫描结果，不含遥测、账号系统、开机启动项或常驻扫描服务。
- 扫描结果保存在内存中。引擎可能在本机临时目录展开文件，扫描结束或正常取消时会尝试清理。强制退出或崩溃可能留下临时文件。macOS 可能保留权限记录、诊断信息和系统日志。
- 点击 GitHub 链接会在浏览器中打开外部网站，适用 [GitHub 隐私声明](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement)。点击软件许可会打开 [Open Source Initiative 的 GPL v2 页面](https://opensource.org/license/gpl-2.0)。选择网络卷时，macOS 可能访问相应的文件服务器。
- 请只扫描你有权访问的内容。软件按现状提供，在适用法律允许的范围内不提供担保。可能出现误报和漏报。使用前请阅读本文和[许可全文](LICENSE)。

## 许可与素材

| 内容 | 许可或权利归属 |
| --- | --- |
| 本项目的应用源码、构建脚本及程序配置 | [GNU GPL 第 2 版，仅限此版本](LICENSE)（`GPL-2.0-only`）。再分发时须遵守 GPL 的许可、通知及相应源码等要求。 |
| README 与构建指南中维护者有权授权的原创说明文字 | [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/deed.zh-hans)。分享或改编须署名、保留许可链接并标明修改，请勿用于商业目的。 |
| [ClamAV 1.4.7 扫描引擎](https://docs.clamav.net/manual/Development/libclamav.html) | 采用 GNU GPL v2。引擎源码可在[项目 Releases](https://github.com/flythemoon/SilverWolf999/releases) 中单独下载。 |
| 解包组件、病毒库、第三方素材及商标 | 归各权利人所有，适用各自许可或使用条件。文档的 CC 许可不适用于这些内容，也不限制 GPL 授予的软件权利。 |

本项目是《崩坏：星穹铁道》中的角色银狼LV.999的非官方同人二创，供个人非商业兴趣交流。项目与 HoYoverse、COGNOSPHERE及其关联公司无隶属、合作或赞助关系，未获官方背书，不代表官方立场。相关创作规则及适用范围请参阅 HoYoverse 的[《崩坏：星穹铁道》同人衍生作品创作指引 V2.0](https://hsr.hoyoverse.com/zh-cn/news/125457)（生效日期：2024年8月23日）。

为避免法律管辖区争议，此软件制作于中国大陆（中国内地）、日本和俄罗斯**以外**的地区。软件的创作者**不位于**中国大陆（中国内地）、日本和俄罗斯。因此适用于“《崩坏：星穹铁道》同人衍生作品创作指引 V2.0”，内说明的：“为免争议，本公告内容不适用大陆地区发行的Honkai: Star Rail简中版本（即“崩坏：星穹铁道”）及在日本地区发行的Honkai: Star Rail日语版本。” <br>
COGNOSPHERE (HoYoverse) 和 miHoYo 可能都拥有《崩坏：星穹铁道》或"Honkai: Star Rail"中的角色、原画及其他游戏素材的相关权利。由于miHoYo及相关位于中国大陆（中国内地）的子公司遵守不同的法律且位于不同的法管辖区（司法管辖区），当COGNOSPHERE (HoYoverse)和miHoYo的规定冲突时，我们会优先遵循COGNOSPHERE (HoYoverse)的相关同人作品创作规定。

Copyright © COGNOSPHERE. 《崩坏：星穹铁道》的角色、原画及其他游戏素材的相关权利归COGNOSPHERE及相关权利人所有。其他不源自《崩坏：星穹铁道》的内容及其相关权益（包括知识产权）归各自权利人所有。

本仓库和应用中的 GIF 和头像（Logo）来自互联网。第三方创作者对其原创部分保留相应权利。这些图片和动图不在本项目的 GPL 或 CC 授权范围内。**如有侵权，请联系删除。** 请通过 [GitHub Issues](https://github.com/flythemoon/SilverWolf999/issues/new) 提供作品出处、涉及位置及权利说明，维护者将核实并移除或替换相关内容。请勿在公开反馈中提交私人文件、完整扫描记录或恶意样本。

扫描引擎由 [ClamAV](https://www.clamav.net/) 提供。银狼999扫描器的部分内容使用OpenAI软件辅助编写。

---

## English

Please read this document before using the app.

Requires macOS 14.8 or later on a Mac with Apple silicon or an Intel processor.<br>
Silver Wolf 999 Scanner is written in Swift. It currently runs only on macOS, with possible support for other operating systems in the future.

Want Silver Wolf LV.999 to check your Mac for trouble? Silver Wolf 999 Scanner uses ClamAV 1.4.7 to scan files locally on macOS. It never deletes, modifies or quarantines scanned files, even when it detects a threat.

[Build guide](BUILD.md#english) · [Software license](LICENSE) · [Report an issue](https://github.com/flythemoon/SilverWolf999/issues)

> **Source code and downloads.** Expand **Assets** under v0.2.2 on the [Releases page](https://github.com/flythemoon/SilverWolf999/releases). To run the app, download `SilverWolf999-v0.2.2-macOS-Universal.zip`. The app includes ClamAV and its signature databases.
>
> For the scanner source, choose either of the archives GitHub generates automatically, `Source code (zip)` or `Source code (tar.gz)`. The ClamAV 1.4.7 engine source is available separately on the same page as `clamav-1.4.7-Source-code.zip`. If you build the app yourself, follow the [build guide](BUILD.md#english) to prepare the compiled engine and official databases. The build bundles four character GIFs and a portrait from [assets](assets/) and uses system icons if any artwork is missing.

### Using the scanner

Download the app from [Releases](https://github.com/flythemoon/SilverWolf999/releases) and unzip it, or build it yourself using the [build guide](BUILD.md#english). Double-click the app to open it. No installation is required. You can move the app to your Applications folder if you like.

We provide the ClamAV source archive (`clamav-1.4.7-Source-code.zip`) on the [Releases page](https://github.com/flythemoon/SilverWolf999/releases) to meet the source distribution requirements of ClamAV’s GPL v2 license. If you don’t plan to build the scanner from source, you can skip this download and use the prebuilt app directly.

This app has not been notarized by Apple. If your Mac says the app can’t be opened, temporarily override your Mac’s security settings to open it. For details, see [Apple Support](https://support.apple.com/en-us/102445#openanyway).

Use the button in the bottom bar to switch between Chinese and English. Your choice lasts only for the current session.

![Home screen](screenshots/mainpage_en.png)

| Mode | Coverage |
| --- | --- |
| Quick Scan | Downloads and common user and system startup folders |
| Full Scan | Readable files on the startup disk, skipping external volumes, symbolic links and some system or virtual directories |
| Custom Scan | Select one or more files, folders or external drives. To check the target of a symbolic link, select the actual file or folder. |

<br>

![No threats found](screenshots/notfound_en.png)

**Scan results.** Silver Wolf 999 Scanner lists the threats it detects. If it finds none, the list stays empty. The scanner skips items it cannot access. Make sure the app has the necessary file permissions, or use Custom Scan to select the items yourself.

![Threats found](screenshots/found_en.png)

**Handling threats.** Silver Wolf 999 Scanner takes no action automatically. If you decide to delete a flagged file, click the folder icon next to the detection or follow the displayed path to its folder. You can then delete the file manually in Finder.

**Limitations.** The engine attempts to unpack and inspect supported archives. Permissions, encryption, size, nesting depth, timeouts and unsupported formats can limit coverage. Review the **Skipped or incomplete** tab. A clean result does not guarantee that every item was examined or that a file is safe.

**Updates.** Signatures are bundled at build time. The footer shows the date of the daily database. The app does not update automatically, so older signatures may miss new threats. Open the [project page](https://github.com/flythemoon/SilverWolf999) from About to check for releases. Visiting the page does not update the app or its signatures.

### Quitting and uninstalling the app (plus a little Easter egg)

The scanner is designed to leave no files of its own behind after a normal exit. To uninstall it, quit the app and drag it to the Trash.

The scanner tries to clean up its temporary files when you quit. See [Privacy and use](#privacy-and-use) for details.

When you try to quit, Silver Wolf LV.999 will ask you to stay!

![Silver Wolf LV.999 on the quit confirmation screen](screenshots/quit_en.png)

### Privacy and use

- Scans run locally. The app does not upload files, paths or results. It has no telemetry, accounts, login items or resident scanning service.
- Results stay in memory. The engine may extract data to a temporary directory and attempts to remove it after completion or normal cancellation. A crash or forced quit can leave temporary files. macOS may retain permission records, diagnostics and system logs.
- Opening GitHub in your browser is subject to the [GitHub Privacy Statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement). The software license link opens the [GPL v2 page at the Open Source Initiative](https://opensource.org/license/gpl-2.0). Selecting a network volume may cause macOS to contact the file server.
- Only scan content you are authorized to access. The software is provided as is, without warranty to the extent permitted by law. False positives and missed detections are possible. Please review this guide and the [license](LICENSE) before use.

### Licensing and artwork

| Material | Terms |
| --- | --- |
| Application source code, build scripts and configuration files | [GNU GPL version 2 only](LICENSE) (`GPL-2.0-only`). When redistributing the software, comply with the GPL requirements for license terms, notices and corresponding source code. |
| Original text in this README and the build guide that the maintainer has the right to license | [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/). When sharing or adapting this text, credit the author, keep the license link and indicate any changes. Do not use it for commercial purposes. |
| [ClamAV 1.4.7 scanning engine](https://docs.clamav.net/manual/Development/libclamav.html) | Licensed under GNU GPL v2. The engine source is available separately on the [Releases page](https://github.com/flythemoon/SilverWolf999/releases). |
| Unpacking components, signature databases, third-party artwork and trademarks | Their respective owners retain their rights. Their own terms apply. The documentation license does not cover these materials or restrict the rights granted by the GPL. |

This unofficial fan project is inspired by Silver Wolf LV.999 from *Honkai: Star Rail*. It was created for fans to share and enjoy on a personal, noncommercial basis. The project is independent of HoYoverse, COGNOSPHERE and their affiliates. None of these companies has partnered with, sponsored or endorsed the project, and it does not represent their views. For the guidelines and their scope, see HoYoverse’s [Honkai: Star Rail Fan Creations Guide v2.0](https://hsr.hoyoverse.com/en-us/news/125457), effective August 23, 2024.

To clarify our position on jurisdiction, this software was developed **outside** mainland China, Japan and Russia. Its creator is **not based in** any of these places. On that basis, we understand the *Honkai: Star Rail Fan Creations Guide v2.0* to apply to this project. The preface says the guide does not cover the Simplified Chinese edition released in mainland China or the Japanese edition released in Japan.

COGNOSPHERE (HoYoverse) and miHoYo may both hold rights to the characters, original artwork and other materials from *Honkai: Star Rail* (《崩坏：星穹铁道》). Since miHoYo and its relevant subsidiaries in mainland China operate in a different jurisdiction under different laws, we give priority to COGNOSPHERE’s fan creation guidelines if they conflict with miHoYo’s.

Copyright © COGNOSPHERE. Rights to the characters, original artwork and other game materials from *Honkai: Star Rail* belong to COGNOSPHERE and the relevant rights holders. All other materials and associated rights, including intellectual property rights, that do not derive from *Honkai: Star Rail* belong to their respective owners.

The GIFs and the portrait used as the app logo come from online sources. Third-party artists retain the rights to their original contributions. The project's GPL and CC licenses do not cover these images or animations. **For copyright concerns or removal requests**, please [open an issue](https://github.com/flythemoon/SilverWolf999/issues/new) identifying the original work, where it appears and your rights. The maintainer will review the report and remove or replace the material as appropriate. Do not post private files, full scan logs or malware samples in public issues.

Scanning is powered by [ClamAV](https://www.clamav.net/). Parts of Silver Wolf 999 Scanner were written with the help of OpenAI software.
