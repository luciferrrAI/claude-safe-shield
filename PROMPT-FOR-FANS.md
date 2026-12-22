# 📋 零安装纯提示词版（适合纯小白直接复制使用）

> **出品：Luciferrr的AIGC世界**（抖音 / X 同名 · GitHub [@luciferrrAI](https://github.com/luciferrrAI)）  
> 不贩卖 AI 焦虑，只把最前沿的多 Agent 生产力变成每个人拿来即用的武器。关注获取更多免折腾 AI 实战黑科技与开源 Skill！

**Windows 10/11、macOS、Linux 和 WSL2 共用下面这一段。** 无需安装 Skill。先在代理客户端里添加好节点，再把下方代码框整段复制到有本地终端权限的 Orca、Codex、Antigravity 或 Cursor。填好节点名称和固定出口 IPv4，别把订阅链接、密码或私钥发到聊天里。

Windows 用户请在平时运行 Claude 的 PowerShell 里验收。直接双击应用或运行 claude.exe 会绕过启动检查。

---

```text
请在我的电脑上配置 Claude Code 的代理、启动检查和隐私权限。直接使用本地工具完成，不依赖外部 Skill 或仓库脚本。先读取配置，修改前备份，只增量合并，保留无关设置，不输出凭据。

我的代理客户端里已有的节点名称：【填这里】
我确认的固定出口 IPv4：【填这里】

先识别 Claude 实际运行环境、终端和可执行文件。分不清 Windows 原生与 WSL2 时，先问我在哪个终端启动 Claude。只执行对应平台的步骤。若信息缺失，先问我，不要把当前检测到的 IP 自动当成可信出口。未安装 Claude Code 时先引导我按官方方式安装。

1. 配置代理并实测
   - 检测我本机正在使用的代理客户端（如 Clash Party / Mihomo Party / Clash Verge Rev / Surge）。
   - 生成并启用全局覆写（不要直接改原订阅文件以免更新丢失）：将 anthropic.com、claude.ai、claude.com、claudeusercontent.com、hcaptcha.com、challenges.cloudflare.com 以及双探针域名 api.ipify.org、ipinfo.io 全部锁死走我上面提供的固定节点（若配置链式代理 dialer-proxy 超时但本机可直连该节点端口，则自动切换为精准分流直连该固定节点）。
   - 检查原配置是否包含国内直连分流规则；若用户使用的是纯单节点自建配置（缺少国内规则），自动在 MATCH 前补上 GEOSITE,cn,DIRECT 与 GEOIP,CN,DIRECT，防止开启 TUN 后刷抖音/微信偷跑 VPS 流量。
   - 上述 GEOSITE、GEOIP 和以下 YAML 设置仅用于支持它们的 Mihomo 客户端。Surge 使用客户端原生规则。修改前检查现有规则顺序，确保固定节点规则优先。
   - Mihomo 使用 fake-ip、respect-rules: true 和可用的加密 DNS，保留可解析代理节点的 proxy-server-nameserver。关闭客户端全局 IPv6，并在覆写中设置顶层 ipv6: false 和 dns.ipv6: false。不要禁用 Windows 系统网卡的 IPv6。
   - Clash Party 如需直接编辑 mihomo.yaml，先告知代理会短暂中断，正常退出客户端，确认进程退出后再读取并修改基础配置。不要直接编辑生成的 work/config.yaml。重启后核对基础配置、生成配置和运行内核，确认 IPv6 已关闭、规则模式和 TUN 已开启。无法读取内核时标记未验证。订阅更新后提醒我复查。
   - 分别请求 https://api.ipify.org 和 https://ipinfo.io/ip。Windows 用系统 curl.exe，其他平台用 curl，参数为 -q -4 -fsS --http1.1 --max-time 6 --retry 1。两次都必须成功且去掉首尾空白后与预期 IPv4 完全相同。检查连接日志，确认探针和 Claude 使用相同策略，抖音等国内网站走直连。探针异常时先排查，暂不登录。

2. 为当前终端创建启动检查
   - 保留真实 CLI，记录其绝对路径以避免递归。仅当唯一参数是 --version、-v、--help 或 -h 时跳过探针。其他调用每次都执行第 1 步的双探针检查。任一超时、失败、空响应或 IP 不符都必须停止启动并提示原因。成功后原样转发参数和退出状态。只检查启动时的出口，不承诺持续监控。

   【Windows 原生，PowerShell 5.1 或 7】
   - 用 Get-Command claude.exe -CommandType Application 定位程序，也检查 $HOME\.local\bin\claude.exe。确认目标 PowerShell 的 $PROFILE.CurrentUserCurrentHost 路径。遇到已有同名别名、非本方案创建的函数或脚本时不要覆盖。
   - 在该配置文件同目录下创建 ClaudeSafeShield\shield.ps1，定义 function global:claude。安全引用路径，使用系统 curl.exe 并逐次检查 $LASTEXITCODE。失败用 throw 中止函数，不要退出整个终端。成功用 & $target @args 调用真实程序。不要用 Invoke-Expression 或拼接用户参数。
   - 在配置文件中幂等添加带唯一注释的点加载行，保留原内容与编码。不要修改系统 PATH 或放宽执行策略。若策略阻止加载，明确提示未生效。
   - 重新打开同一宿主，确认 Get-Command claude 显示 Function，检查函数来源。5.1 和 7 需要分别配置。CMD、-NoProfile、直接运行 claude.exe 或直接调用它的 GUI 均不受保护。

   【macOS、Linux 或 WSL2 内的 Linux CLI】
   - 创建可执行的 ~/bin/claude 包装脚本，失败时 exit 1，成功时 exec "$REAL_CLAUDE" "$@"。按当前 Bash 或 Zsh 的实际加载顺序，在对应启动文件中幂等加入带标记的 export PATH="$HOME/bin:$PATH"。在新的登录和交互 Shell 中分别用 command -v claude 确认命中包装脚本。

3. 配置隐私权限
   - 读取 CLAUDE_CONFIG_DIR 指定目录下的 settings.json，未指定则用用户主目录下的 .claude/settings.json。保留已有字段，将 Read(~/.ssh/**)、Read(~/.aws/**)、Read(~/.gnupg/**)、Read(**/.env)、Read(**/.env.*) 去重加入 permissions.deny。
   - Windows 另加 Read(~/AppData/Local/Google/Chrome/User Data/**)、Read(~/AppData/Local/Microsoft/Edge/User Data/**)、Read(~/AppData/Roaming/Mozilla/Firefox/Profiles/**)。原生 Windows 不启用 Bash 沙盒。Read 规则不能隔离所有子进程。
   - macOS、Linux 或 WSL2 按实际浏览器配置目录添加 Read 规则。确认系统支持并满足依赖后再将 sandbox.enabled 设为 true。写回后验证 JSON，并引导我用 /permissions 核对权限。

4. 验收、登录和卸载
   - 用临时副本和模拟程序验证双探针匹配时放行、第二个探针不匹配或超时时拦截，不改真实出口做测试。单独运行 claude --version 不能证明探针生效。
   - 列出已通过、失败、未验证的项目和备份路径。通过后再引导我用独立浏览器配置和已验证的 claude 命令自行登录，不要收集授权链接、验证码或令牌。
   - 告诉我如何更换固定 IP 及卸载。Windows 仅删除本次添加的加载行和脚本后重开终端。Unix 仅删除本次创建的包装脚本和 PATH 标记段。代理及权限设置按备份逐项还原，保留后续修改。
```
