# 经典泽 Companion · fork 说明

本仓库是 [Pal-AI-Lab/Coopanion](https://github.com/Pal-AI-Lab/Coopanion) 的 AGPL-3.0-or-later 衍生版，基线是上游 `v0.2.30`（commit `d24a554`）。完整修改后的源码就在本仓库；分发本应用的二进制时，需要同时提供这份对应源码并保留 `LICENSE` 与上游署名。

## 当前第一版改了什么

- 产品身份：`package.json` 的名称、`productName`、描述和作者改成 `jingdianze-companion` / `Jingdianze Companion`；`electron-builder.yml` 的 `appId`、安装包与快捷方式名跟着改
- 默认角色名：`DISPLAY_NAME` 从 `Coo` 改为 `经典泽`
- 默认形象：`DESKTOP_PET_DEFAULTS.skin.figure` 从 `coo` 改为内置形象包 `jingdianze`，`scheme` 为空
- 新增内置形象包 `packages/cortico-world-desktop-pet/web/jingdianze/`：
  - `figure.js` 使用 Coopanion 自带的 kit 身体，手绘通过 SVG `<image>` 输出
  - `art/idle/000.png`–`047.png` 是从用户提供的「待机呼吸休闲.webm」按 8 fps 抽取的 48 帧透明动画
  - 其余动作用户提供的原画视频抽帧：开心、红温、嫌弃、推眼镜、被抓起悬空、睡觉、工作、碎碎念、左右张望、走路
  - `figure.json` 的词汇表沿用 kit 的标准表情／动作 id，让 bot 可以调用
- 默认关闭匿名统计（`core/companion.ts` 的 `companion.telemetry`）和自动更新（`core/update-settings.ts` 的 `AUTO_UPDATE_DEFAULT`）；更新测试里显式传入 enabled，以测试开启更新时的行为
- 更新了受默认角色变化影响的桌宠测试断言

## 当前仍是第一版原型

- 产品元数据、11 种语言界面里的 `Coopanion` / `Coo` 文案和桌宠窗口标题已换牌；设置窗口图形字标、代码注释、内部环境变量、数据目录名等仍保留上游标识
- 自动更新默认关闭，但更新源地址仍指向上游；发布前要改成自己的 Release 源，或彻底移除自动更新。`app/updater.cjs` 与 `app/main.cjs` 的更新地址尚未改
- 新形象是「静帧 + 48 帧待机循环 + kit 的外壳物理」，不是完整分件绑骨。用户提供的其余 WebM 动画目前只用了代表帧，后续可把工作、走路、睡觉等也扩成逐帧组
- 已生成 Windows x64 **便携版 zip**（`dist/Jingdianze-Companion-0.2.30-jdz.1-win-x64-portable.zip`）；NSIS 安装包在下载 NSIS 资源时遇到网络超时，尚未产出
- 装有官方上游 Coopanion 的机器上不要直接共用同一个安装目录；发布前建议把 `app/main.cjs` 中的数据目录也改成独立名称
- 美术素材由用户提供。代码按 AGPL-3.0-or-later；这些素材是否随源码一并公开、以什么许可公开，发布前要由用户决定

## 开发

```powershell
pnpm install
pnpm run build:cortico
pnpm run dev
```

安装、运行和上游功能说明见 `README_zh.md`。上游版权与许可证文本在 `LICENSE`。

## 对外开源与粉丝分发

1. 在 GitHub 等平台新建公开仓库，推送本仓库源码（包含 `LICENSE`、`FORK.md` 与 `packages/cortico-world-desktop-pet/web/jingdianze/` 的美术素材）；`vendor/cortico` 是指向上游公开仓库的 git submodule，clone 后执行 `git submodule update --init`。
2. 发布二进制前，把 `package.json` 的 `homepage`、`app/main.cjs` 和 `app/updater.cjs` 中的 GitHub 地址换成自己的仓库，或保持自动更新默认关闭并在界面中去掉更新检查；否则手动检查更新仍会指向 Coopanion 上游。
3. Windows 安装包/便携版用 `pnpm run build:installer` 构建；设 `COOPANION_CHANNEL=portable` 生成便携 zip。产物在 `dist/`。
4. 粉丝拿到的每条下载链接旁给同一版本的完整源码链接（或随包附源码归档），保留上游 `LICENSE`、版权声明和本 `FORK.md`。这是 AGPL-3.0-or-later 对二进制分发的要求。
5. 粉丝第一次运行需在设置窗口连接一个模型服务（支持 DeepSeek、豆包等，需自己的 API Key 或账号）；不想配置 Key 的路线是之后加一个自建的中转服务，不能把开发者的 Key 打进安装包。

当前 `FORK.md` 对应的是一份本地修改，还没有远程仓库、签名安装包或公开发布。
