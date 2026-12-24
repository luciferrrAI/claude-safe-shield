# 🛡️ Claude Safe Shield —— macOS / Windows / Linux 安装与配置（Skill）

> ### ✨ 作者 · Luciferrr的AIGC世界
> **不贩卖 AI 焦虑，只把最前沿的多 Agent 生产力变成每个人拿来即用的武器。**  
> 从 Claude + Codex + Gemini 多模型协同实战、免折腾防封基建，到真正能跑通商业闭环的 AIGC 工作流与开源 Skill——帮你省下独自踩坑的几十个小时，把时间留给创造本身。
>
> - 🎬 **抖音**：**`Luciferrr的AIGC世界`**（搜索关注，获取保姆级实机演示与最新 AI 黑科技）
> - 🐦 **X (Twitter)**：**`Luciferrr的AIGC世界`**
> - 💻 **GitHub**：[@luciferrrAI](https://github.com/luciferrrAI)（如果这个护盾帮到了你，欢迎点个右上角 ⭐ **Star** 支持！）

---

| 平台 | 安装入口 | 适用范围 |
| --- | --- | --- |
| Windows 10 / 11 | [PowerShell 安装与卸载](skills/claude-safe-shield/references/windows.md) | 原生 claude.exe，支持 PowerShell 5.1 / 7 |
| macOS / Linux / WSL2 | [安装 Skill](#安装-skill) | Bash 脚本和对应平台的沙盒配置 |

### Windows 快速安装

先安装原生 Claude Code，按 [Windows 指南](skills/claude-safe-shield/references/windows.md) 配置代理并核对两个出口探针。[下载 ZIP](https://github.com/luciferrrAI/claude-safe-shield/archive/refs/heads/main.zip) 并解压，在仓库根目录打开 PowerShell，运行：

```powershell
.\skills\claude-safe-shield\scripts\install_ip_fuse.ps1 -ExpectedIP (Read-Host '输入固定出口 IPv4')
```

重开同一种 PowerShell，确认 `Get-Command claude` 显示 `Function`。脚本只安装当前 PowerShell 宿主的启动检查。直接调用 exe、CMD 和绕过配置文件的桌面应用不受保护。隐私规则需另行合并，Bash 沙盒需使用 WSL2。

### macOS 功能概览

1. **代理精准锁死 + 防验证分裂 + 防 IPv6 侧漏 & 国内断连**
   - 日常刷抖音、豆包、微信走本地宽带直连（内置国内分流兜底 + 自动关闭 IPv6，既堵死国内原生 IPv6 侧漏，又防止无 IPv6 路由器下国内网站断连，绝不偷跑你的 VPS 流量），看视频/跑其他 AI 继续走高速机场；**仅把 Claude 全家桶 + 登录验证码（`hcaptcha` / `Cloudflare`）精准锁死到你的干净固定 IP**（彻底解决网页登录报 `Couldn't verify your browser` 和 DNS 劫持黄标）。
2. **启动前双探针 IP 保险丝（断网熔断开关）**
   - 每次你或 Orca 启动 `claude` 前，自动通过双探针核对当前出口是否严格等于你的固定 IP；**哪怕哪天忘了开代理、代理闪退、或手滑关了虚拟网卡（TUN），直接红牌拦截退出**，绝不向 Anthropic 发出任何一条国内直连请求！
3. **macOS 原生内核沙盒 + 隐私目录黑名单**
   - 开启 Claude Code 原生沙盒（把写入权限死死关在当前项目目录内，防误删系统/桌面文件），并拉黑 `~/.ssh`、`~/.aws`、浏览器 Cookie、`.env` 密钥文件防越权读取。
4. **干净独立浏览器首次登录指引**
   - 配套独立 Chrome Profile + WebRTC 防漏 + `BROWSER=echo claude` 无污染首次授权流程。

---

## 📦 仓库文件结构一览

```text
claude-safe-shield/
├── README.md                         # 项目介绍与 30 秒极速上手指南
├── PROMPT-FOR-FANS.md                # 零安装纯提示词版（直接复制发给 AI 即可自动配置）
└── skills/
    └── claude-safe-shield/
        ├── SKILL.md                  # 核心跨平台 Skill（兼容 Orca / Codex / Antigravity / Cursor / Claude Code）
        ├── scripts/
        │   ├── install_ip_fuse.ps1   # Windows 安装与卸载
        │   ├── windows_fuse.ps1      # PowerShell 启动检查模板
        │   ├── check_party_ipv6.sh   # macOS Clash Party 配置检查
        │   └── install_ip_fuse.sh    # 双探针 IP 保险丝一键安装 & 一键卸载脚本
        └── references/
            ├── windows.md                   # Windows 配置和验收
            └── clash-override-templates.md  # Clash Party / Clash Verge Rev / Surge 标准覆写与排障手册
```

---

## 安装 Skill

### 方式一：一行命令安装 Skill（推荐）
```bash
npx skills add luciferrrAI/claude-safe-shield
```

### 方式二：手动放入本地 Skills 目录（macOS / Linux）
下载本仓库压缩包解压后，把 `skills/claude-safe-shield` 复制到全局 Skills 目录：
```bash
mkdir -p ~/.agents/skills
cp -R skills/claude-safe-shield ~/.agents/skills/
```
*(Antigravity 用户也可放入 `~/.gemini/config/skills/claude-safe-shield`。)*

### 方式三：纯提示词版（Windows / macOS / Linux / WSL2）
甚至不用装 Skill！直接打开仓库里的 [PROMPT-FOR-FANS.md](./PROMPT-FOR-FANS.md)，复制里面的提示词发给你的 Codex / Antigravity 即可。

---

## 💬 装好后怎么用？（只说一句话）

打开你的 **Orca / Codex / Antigravity / Cursor**（先用任一已联网的 AI 助手来帮你配置 Claude 环境），直接发送：

> **帮我开启 Claude 本机防封护盾，我的固定节点是：`【把你的干净 VPS 节点链接或 SOCKS5 信息贴在这里】`**

AI 就会自动检测你电脑上的 Clash Party / Clash Verge Rev / Surge，自动写好全局覆写、装好双探针 IP 保险丝、配好原生沙盒与隐私黑名单，并帮你实测验收！

---

## 🌐 独立浏览器防漏 & 首次安全登录保姆级清单

Claude CLI 首次登录会拉起浏览器完成授权，网页端比纯 CLI 多一层浏览器检测。按下面 **5 步**操作最稳（全程约 1 分钟）：

1. **新建独立的干净 Chrome Profile（不与日常浏览混用）**
   - 打开 Chrome，点窗口右上角头像 → 最底部 **`+ 添加`（Add）** → 选择 **「在不登录账号的情况下继续」**；
   - 命名为 `Claude专用` 并完成，避免同步旧插件、国内网站历史和 Cookie。
2. **安装 `WebRTC Control` 防漏插件**
   - 在新建的 `Claude专用` 窗口里打开 [Chrome 网上应用店](https://chromewebstore.google.com/)，搜索并安装 **`WebRTC Control`**（或 `WebRTC Leak Prevent`）；
   - 点右上角拼图图标将其固定，确认图标处于**开启状态**。
   - *(注：如果之后在日常 Chrome 窗口打开 IP 检测站看到 WebRTC 提示“可能泄露”，先核对显示的是否为你的代理节点 IP 而非本地真实 IP，以及是否切回了 `Claude专用` 窗口；纯 CLI 调用本身无 WebRTC 协议。)*
3. **检查代理兜底分组与开关**
   - 确认代理客户端处于 **「规则」模式 + 开启「虚拟网卡 / TUN」**，且 **IPv6 已关闭**；
   - 检查代理组中的 **`漏网之鱼`（兜底规则）** 指向你的海外代理分组而非 `DIRECT`（避免登录时的验证或 CDN 子域名掉回直连）。
4. **使用 `BROWSER=echo claude` 无污染授权登录**
   - 在终端运行 `BROWSER=echo claude`（Windows 用户先确认在已装保险丝的 PowerShell 里运行 `claude`）；
   - 它不会自动拉起旧浏览器，而是直接打印授权链接；把链接复制到 **`Claude专用`** 窗口里打开并完成授权即可。
5. **拒绝主目录全局授权（Safety Check）**
   - 首次启动若当前目录是用户主目录（`~`），在 Safety Check 界面直接按回车选 **`No, exit`**；
   - 日常仅在**具体项目文件夹**或 **Orca Git Worktree** 里运行 Claude，这样原生沙盒才能把写入范围牢牢锁在单个项目内。

---

## ❓ 常见问题

- **在 Orca 里让 Claude 抓取国内链接（如抖音分享页）会泄漏国内 IP 给 Anthropic 吗？**
  - **不会**。抓国内网页的请求在本地命中直连规则直接发给国内站点（不浪费 VPS 流量），而 Claude CLI 与 Anthropic API 的通信仍独立走你的固定海外出口。
- **macOS / Linux 如何更换固定 IP 或卸载？**

- **更换新的固定出口 IP**：直接对 AI 说“帮我把 Claude 护盾的固定节点换成 `xxx`”，或运行：
  ```bash
  bash ~/.agents/skills/claude-safe-shield/scripts/install_ip_fuse.sh 你的新IP
  ```
- **一键卸载 IP 保险丝**：
  ```bash
  bash ~/.agents/skills/claude-safe-shield/scripts/install_ip_fuse.sh --uninstall
  ```
