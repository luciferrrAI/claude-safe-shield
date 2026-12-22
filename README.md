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

## macOS / Linux 如何更换固定 IP 或卸载？

- **更换新的固定出口 IP**：直接对 AI 说“帮我把 Claude 护盾的固定节点换成 `xxx`”，或运行：
  ```bash
  bash ~/.agents/skills/claude-safe-shield/scripts/install_ip_fuse.sh 你的新IP
  ```
- **一键卸载 IP 保险丝**：
  ```bash
  bash ~/.agents/skills/claude-safe-shield/scripts/install_ip_fuse.sh --uninstall
  ```
