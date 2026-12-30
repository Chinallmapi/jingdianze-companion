# 泽宝小屋 · 开发与上游说明

本仓库是 [Pal-AI-Lab/Coopanion](https://github.com/Pal-AI-Lab/Coopanion) 的 AGPL-3.0-or-later 衍生版，基线是上游 `v0.2.30`（commit `d24a554`）。已发布 Windows 安装包的对应源码见[各版本发布页](https://github.com/ZebaoHouse/Zebao/releases)中的 `Zebao-版本号-Source.zip`。仓库标签和安装包的源文件可能不同。分发本应用的二进制时，需要同时提供这份对应源码并保留 `LICENSE` 与上游署名。

## 早期版本变更记录

以下记录描述最初的分支与历史版本，保留当时的技术名称。当前功能与安装说明请看[泽宝首页](README.md)。

### 初版改动

- 产品身份：`package.json` 的名称、`productName`、描述和作者改成 `jingdianze-companion` / `Jingdianze Companion`；`electron-builder.yml` 的 `appId`、安装包与快捷方式名跟着改
- 默认角色名：`DISPLAY_NAME` 从 `Coo` 改为 `泽宝`
- 默认形象：`DESKTOP_PET_DEFAULTS.skin.figure` 从 `coo` 改为内置形象包 `jingdianze`，`scheme` 为空
- 新增内置形象包 `packages/cortico-world-desktop-pet/web/jingdianze/`：
  - `figure.js` 使用 Coopanion 自带的 kit 身体，手绘通过 SVG `<image>` 输出
  - `art/idle/000.png`–`047.png` 是从用户提供的「待机呼吸休闲.webm」按 8 fps 抽取的 48 帧透明动画
  - 其余动作用户提供的原画视频抽帧：开心、红温、嫌弃、推眼镜、被抓起悬空、睡觉、工作、碎碎念、左右张望、走路
  - `figure.json` 的词汇表沿用 kit 的标准表情／动作 id，让 bot 可以调用
- 默认关闭匿名统计（`core/companion.ts` 的 `companion.telemetry`）和自动更新（`core/update-settings.ts` 的 `AUTO_UPDATE_DEFAULT`）；更新测试里显式传入 enabled，以测试开启更新时的行为
- 更新了受默认角色变化影响的桌宠测试断言

### 原型时期的限制

- 产品元数据、11 种语言界面里的 `Coopanion` / `Coo` 文案、桌宠窗口标题、应用图标、数据目录名和发布地址已换成 `Jingdianze Companion` 与 `Chinallmapi/jingdianze-companion`；设置窗口字标已改为纯文字 Jingdianze，部分内部环境变量和代码注释仍保留上游名称
- 自动更新默认关闭；`electron-builder.yml`、`app/main.cjs`、`app/updater.cjs` 和设置窗口的发布地址已指向 `Chinallmapi/jingdianze-companion`
- 新形象是「静帧 + 48 帧待机循环 + kit 的外壳物理」，不是完整分件绑骨。用户提供的其余 WebM 动画目前只用了代表帧，后续可把工作、走路、睡觉等也扩成逐帧组
- 已生成 Windows x64 **NSIS 安装包**（`dist/Jingdianze-Companion-Setup-0.2.30-jdz.3.exe`）和**便携版 zip**（`dist/Jingdianze-Companion-0.2.30-jdz.3-win-x64-portable.zip`）；两个产物都未做代码签名，Windows 可能显示未知发布者
- 公开源码仓库：<https://github.com/ZebaoHouse/Zebao>；`vendor/cortico` 是子模块，克隆时执行 `git submodule update --init`
- 美术素材由用户提供。代码按 AGPL-3.0-or-later；这些素材是否随源码一并公开、以什么许可公开，发布前要由用户决定

## 0.2.30-jdz.3 启动修复

- 修复 `jdz.2` 打包时把桌宠前端仍依赖的通用外观工具 `web/coo/coo.js` 一并排除、导致桌宠窗口一直停在「启动中」、装扮预览空白的问题
- `notice.ts` 的设置名称表改为读取实际随包发布的经典泽 manifest
- 桌宠默认自称改为「泽宝」，并同步人设、系统提示词、引导和界面文案；形象名仍是「经典泽」

## 0.2.30-jdz.2 粉丝体验清理

- 设置窗口字标改为纯文字 `Jingdianze`，不再显示上游 Coopanion 图形字标；机器人头像和服务商图标换成经典泽原画
- 装扮页与桌宠页只保留内置经典泽；Coo、大肥鱼、哈基米的原画不再随安装包发布，也不在形象选择中出现
- 首次引导只提供经典泽一个形象，默认人设改为经典泽的外形和口吻，去掉 Coo 的 C 形身体与「库…」口癖
- 高级设置、系统提示词、桌面操作提示等剩余 11 种语言文案统一改为 Jingdianze Companion / 经典泽；所有界面内部 URL 指向本仓库

## 开发

```powershell
pnpm install
pnpm run build:cortico
pnpm run dev
```

当前版本的安装与使用见[使用指南](README_zh.md)。上游版权与许可证文本在 `LICENSE`。

## 对外开源与粉丝分发

1. 公开仓库地址是 <https://github.com/ZebaoHouse/Zebao>，包含 `LICENSE`、`FORK.md` 与 `packages/cortico-world-desktop-pet/web/jingdianze/` 的美术素材；fresh clone 后执行 `git submodule update --init`。
2. Windows 安装包/便携版用 `pnpm run build:installer` 构建；设 `COOPANION_CHANNEL=portable` 生成便携 zip。产物在 `dist/`。本机 `pnpm run build:installer` 若遇 NSIS 下载超时或 `mmap` 失败，可把 `TEMP` / `TMP` 指到工作区可写目录，并用 `ELECTRON_BUILDER_NSIS_DIR` 指向解压后的 NSIS 工具链。
3. 当前 GitHub Release 和资产见 <https://github.com/ZebaoHouse/Zebao/releases>。
4. 粉丝拿到的每条下载链接旁给同一版本的完整源码链接（或随包附源码归档），保留上游 `LICENSE`、版权声明和本 `FORK.md`。这是 AGPL-3.0-or-later 对二进制分发的要求。
5. 粉丝第一次运行需在设置窗口连接一个模型服务（支持 DeepSeek、豆包等，需自己的 API Key 或账号）；不想配置 Key 的路线是之后加一个自建的中转服务，不能把开发者的 Key 打进安装包。

当前 Windows 安装包未签名。新版本发布前请验证安装、升级、数据保留和卸载流程。
