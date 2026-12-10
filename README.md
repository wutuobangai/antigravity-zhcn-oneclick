# Antigravity 桌面版 · 一键汉化（Mac / Windows）

把 Google 的 Antigravity Desktop（反重力）界面变成中文。下载、双击、等它跑完。

- Mac 原版不动：汉化是在你电脑上另做一个「Antigravity 中文」副本，想用英文随时打开原版。Windows 是直接汉化本机的 Antigravity，随时能在「汉化中心」切回英文或卸载。
- Google 更新后不用重新下载：把安装文件再双击一次，它会自动换成最新的汉化包。
- 一键完成：认版本、核指纹、等你退出原版、装好后自动打开。
- 不读取、不上传你的账号和登录凭据。

## 哪些电脑能用

| 电脑 | 情况 |
|---|---|
| 苹果 M 系列芯片 Mac | ✅ 能用。汉化包适配到 Antigravity Desktop **2.39.0**，我们整机实测过 2.36.0 |
| 其他 2.x 版本的 Mac | ⚠️ 会先自动检查，能对上才问你要不要试；中文界面没实测 |
| Intel 芯片 Mac | ❌ 不支持（汉化工具只带了苹果芯片的程序） |
| Windows 10 / 11（64 位） | ✅ 下载 Windows 包，双击里面的「双击安装-反重力汉化.cmd」（解不解压都能用） |

不知道自己是哪种芯片：点左上角苹果标志 →「关于本机」，写着 Apple M1/M2/M3/M4 的就是苹果芯片。

## 怎么装

**1. 先装好官方原版。** 从 Google 官网下载 Antigravity Desktop：<https://antigravity.google/download> ，打开一次，看到首页就行。

**2. 下载安装包。** Mac 包约 70MB，汉化包已经放在里面；Windows 包不到 1MB，汉化包（约 70MB）运行时自动下载。

- 国内网络推荐：[从乌托邦 AI 海外站下载](https://wutuobangai.top/antigravity-zhcn.html?utm_source=github&utm_medium=repo&utm_campaign=antigravity-zhcn)
- 或者：本仓库 [Releases](https://github.com/wutuobangai/antigravity-zhcn-oneclick/releases/latest) 里的 `antigravity-zhcn-mac.zip`（Mac）、`antigravity-zhcn-windows.zip`（Windows）
- Windows：双击包里的「双击安装-反重力汉化.cmd」，弹「Windows 已保护你的电脑」点「更多信息 → 仍要运行」，安全软件拦就点「允许」，然后等它跑完。其余看包里的「先看我-使用说明.txt」。下面第 3、4 步是 Mac 的。

**3. 解压，双击「双击安装-反重力汉化.command」。**

第一次双击，苹果会提示「无法验证」。网上下载来的小工具都会这样，按下面做一次就行：

1. 点「完成」关掉提示；
2. 打开「系统设置 → 隐私与安全性」，往下拉，在这个文件名旁边点「仍要打开」；
3. 输入电脑开机密码，再点「打开」。

以后再双击就不会拦了。别去关系统的安全设置。

**4. 等它跑完。** 如果原版开着、手头任务还在跑，它会等你。你忙完回到原版按 `⌘Q` 正常退出，它会自动继续。装好后会自动打开 **Antigravity 中文**，以后从启动台或「应用程序」打开它。

### 不想点系统设置？用终端一行装

打开「终端」（`⌘ 空格` 输入「终端」），粘贴这一行回车。效果一样，不会被拦：

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/wutuobangai/antigravity-zhcn-oneclick/main/install-mac.sh)"
```

回车后什么都没出现，就是连不上 GitHub（这一行脚本放在 GitHub 上）。改用上面的安装包就行。

## 切回英文 / 不想要了

- 切回英文：Mac 退出中文版，打开「应用程序」里原来的 **Antigravity** 就行，原版一直没动过；Windows 在 Antigravity 左上角菜单 →「汉化中心」里切换，或双击安装完成时窗口里写的「卸载汉化」文件。
- Mac 删掉中文版：把 `~/Applications/Antigravity 中文.app` 拖进废纸篓。想清干净，再删这几个：
  - `~/Library/Application Support/AntigravityZhcnMac`
  - `~/Library/Application Support/反重力汉化`
  - `~/Library/Application Support/Antigravity/` 里以 `agy_zhcn_` 开头的文件

## Google 更新了怎么办

把安装文件再双击一次（Mac 先按 `⌘Q` 退出中文版）。它会自动换成最新的汉化包，不用重新下载安装包。

- 能对上：重新汉化；
- 对不上：停下来，告诉你去哪看适配情况，不会把原版弄坏。

新版本我们会尽快跟上，暂时用不了就找我们。

## 装到一半出问题

- 正在生成中文版的那半分钟里，别强行关窗口，它会忽略 Ctrl-C 把这一步做完。
- 如果之后一直提示「中文版客户端文件已变化」或「拒绝覆盖」：按上面「清干净」删掉那几项，再双击重装。
- 还不行就找我们：<https://wutuobangai.top/index.html#wechat> ，或在本仓库提 Issue，贴上终端里最后十几行。

## 说明

- 这不是 Google 官方工具，和 Google 没有关系。Antigravity 的软件和商标归 Google。
- 汉化会改动本机副本的界面文字，副本和原版共用同一个登录。用之前请自己看一下 Google 的使用条款，有顾虑就只用英文原版。
- 本仓库用 MIT 协议，所用开源组件的许可见 [NOTICE](NOTICE)。

---

**想开 Google AI Pro（Gemini Pro 会员）？** 会员在 Antigravity 里的额度比免费号高（以 Google 官方说明为准）。我们的海外站可以开：[wutuobangai.top · Gemini Pro](https://wutuobangai.top/gemini-pro.html?utm_source=github&utm_medium=repo&utm_campaign=antigravity-zhcn)，也能开 ChatGPT、Claude、Grok 会员。

我们是阿浩和几个伙伴做的小团队。更多工具和踩坑记录：[@wutuobangai](https://github.com/wutuobangai) · [资料站](https://cal.wutuobangai.com)
