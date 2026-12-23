# 新手准备：打开终端、安装 Claude Code、接入 DeepSeek

> 返回 [README](README.md)
> 这一篇写给完全没接触过命令行的人——已经会用 Claude Code 的可以直接跳过。

## 1. 怎么打开终端（用 VS Code）

1. 下载并安装 **VS Code**：https://code.visualstudio.com
2. 把 VS Code 改成中文：
   - 打开 VS Code，按 `Command + Shift + P`（Windows 是 `Ctrl + Shift + P`）打开命令面板
   - 输入 `Configure Display Language` 回车 → 选「中文（简体）」→ 按提示重启 VS Code
   - （或者左侧扩展图标里搜 `Chinese`，装中文语言包也可以）
3. 把**你的项目文件夹拖进 VS Code**（或菜单「文件 → 打开文件夹」）
4. 按 `Command + J`（Windows 是 `Ctrl + J`）呼出底部终端
5. 在终端里输入 `claude` 回车，进入 Claude Code

> 如果提示找不到 `claude` 命令 → 看下面第 2 节，先装 Claude Code。

## 2. 怎么安装 Claude Code（用 npm）

前提：电脑上要有 **Node.js**（npm 会跟着 Node.js 一起装上）。

1. 装 Node.js（如果还没有）：打开 https://nodejs.org ，下载 **LTS 版本** 安装
2. 在 VS Code 终端里确认 npm 可用（能显示版本号就行）：

   ```bash
   npm -v
   ```

3. 安装 Claude Code（推荐安装 **v2.1.226** 版本，最好用）：

   ```bash
   npm install -g @anthropic-ai/claude-code@2.1.226
   ```

   （想装最新版的话把版本号换成 `@latest` 即可）

4. 验证安装成功：

   ```bash
   claude --version
   ```

   能显示版本号就成功了。之后在项目文件夹的终端里输入 `claude` 就能进入会话。

> 第一次运行 `claude` 会要求登录 Anthropic 账号（或按提示配置 API）。
> 如果国内使用不方便 → 看下面第 3 节，用 CC Switch 接入 DeepSeek。

## 3. 怎么把 Claude Code 接入 DeepSeek（用 CC Switch）

1. 下载 **CC Switch**（开源桌面小工具，用来切换 Claude Code 的模型供应商）：
   打开 https://github.com/farion1231/cc-switch （官网 https://ccswitch.io ）→ 在 Releases 里下载对应系统的安装包 → 安装并打开
2. 去 **DeepSeek 开放平台** https://platform.deepseek.com 注册，创建一个 **API Key**（复制备用）
   > 💰 要充值才能用——可以先充个 10 块钱试用
3. 在 CC Switch 里：点「添加供应商」→ 选 **DeepSeek** 预设
   （没有预设就手动填：Base URL 填 `https://api.deepseek.com/anthropic`，API Key 填第 2 步的 Key，模型填 `deepseek-flash[1m]`）
4. 保存 → 切换到 DeepSeek 供应商
5. 回到 VS Code 终端，输入 `claude` 回车 —— 就进入用 DeepSeek 驱动的 Claude Code 了

> 依据：DeepSeek 提供 Anthropic 兼容 API，地址是 `https://api.deepseek.com/anthropic`
> （见 https://api-docs.deepseek.com/guides/anthropic_api ）。

## 小抄

| 想做什么 | 怎么做 |
|---------|--------|
| 呼出终端 | VS Code 里按 `Command + J`（Windows `Ctrl + J`） |
| 启动 Claude Code | 终端输入 `claude` 回车 |
| 更新 Claude Code | `npm install -g @anthropic-ai/claude-code@latest` |
