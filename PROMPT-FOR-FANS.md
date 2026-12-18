# 📋 零安装纯提示词版（适合纯小白直接复制使用）

> **出品：Luciferrr的AIGC世界**（抖音 / X 同名 · GitHub [@luciferrrAI](https://github.com/luciferrrAI)）  
> 不贩卖 AI 焦虑，只把最前沿的多 Agent 生产力变成每个人拿来即用的武器。关注获取更多免折腾 AI 实战黑科技与开源 Skill！

如果你还不会安装 Skill 文件夹，直接复制下面整段提示词，粘贴到 **Orca / Codex / Antigravity / Cursor**（需开启本地终端执行权限）中，填上你自己的固定节点信息，AI 就会一步步自动帮你配齐：

---

```text
请作为我的本地环境安全配置助手，帮我在宿主机（免虚拟机）配置「Claude Code 四重防封与隔离护盾」（方案源自 @Luciferrr的AIGC世界 / luciferrrAI/claude-safe-shield）。在修改任何现有配置前先读取并无损合并，不要破坏我原本的配置：

【我的固定干净节点信息】
（在这里粘贴你的 vless:// 或 socks5:// 或 ss:// 节点链接，或写明你代理软件里已有的固定节点名）

请按顺序帮我自动检查并执行以下 4 步，每一步完成后实测验证：

1. 代理精准锁死 + 防验证分裂 + 防 DNS 劫持 + 国内直连兜底：
   - 检测我本机正在使用的代理客户端（如 Clash Party / Mihomo Party / Clash Verge Rev / Surge）。
   - 生成并启用全局覆写（不要直接改原订阅文件以免更新丢失）：将 anthropic.com、claude.ai、claude.com、claudeusercontent.com、hcaptcha.com、challenges.cloudflare.com 以及双探针域名 api.ipify.org、ipinfo.io 全部锁死走我上面提供的固定节点（若配置链式代理 dialer-proxy 超时但本机可直连该节点端口，则自动切换为精准分流直连该固定节点）。
   - 检查原配置是否包含国内直连分流规则；若用户使用的是纯单节点自建配置（缺少国内规则），自动在 MATCH 前补上 GEOSITE,cn,DIRECT 与 GEOIP,CN,DIRECT，防止开启 TUN 后刷抖音/微信偷跑 VPS 流量。
   - 关闭 IPv6（设置顶层 ipv6: false 与 dns.ipv6: false），既堵死国内原生 IPv6 侧漏，又防止无 IPv6 路由器下开启 TUN 访问豆包等国内网站断连（ERR_CONNECTION_CLOSED）。
   - 将 DNS 设为 fake-ip + respect-rules: true，海外 nameserver 仅保留加密 DoH（https://1.1.1.1/dns-query、https://8.8.8.8/dns-query）防止国内运营商劫持，同时确保 proxy-server-nameserver 包含国内加密 DoH 防死循环。
   - 提醒并协助确认开启 TUN（虚拟网卡/增强模式），并在终端实测 curl -s --http1.1 --max-time 6 https://api.ipify.org 与 https://ipinfo.io/ip 均返回我的固定出口 IP。

2. 安装 ~/bin/claude 启动前双探针 IP 保险丝（断网熔断）：
   - 自动查找我本机真实的 claude CLI 二进制路径（若未安装请先提示或协助用官方脚本安装），不要修改原二进制文件以保证自动更新正常。
   - 创建可执行脚本 ~/bin/claude：当参数为 --version/-v/--help/-h 时直接放行（防 Orca 等 IDE 扫描卡顿）；其余情况启动前依次请求 https://api.ipify.org 和 https://ipinfo.io/ip（--http1.1，超时 6 秒，最多重试 2 轮）。只有返回 IP 严格等于我的固定出口 IP 时才 exec 放行真实 claude；否则打印醒目的「⛔ [Claude IP 保险丝已拦截]」及当前实际 IP 并 exit 1 拒绝联网启动。
   - 将 export PATH="$HOME/bin:$PATH" 幂等写入 ~/.zshrc 和 ~/.zprofile，并用 zsh -lc 'which claude' 与 zsh -ic 'which claude' 双重验证命中 ~/bin/claude。

3. 开启 Claude Code 原生沙盒 + 隐私目录黑名单：
   - 读取并无损合并 ~/.claude/settings.json，开启 "sandbox": { "enabled": true }，并在 "permissions.deny" 中禁止读取 ~/.ssh/**、~/.aws/**、~/.gnupg/**、Chrome 配置/Cookie 目录以及 **/.env 和 **/.env.*。

4. 验收与首次安全登录指引：
   - 汇总展示所有实测结果，并一步步教我如何新建不登录账号的干净 Chrome Profile + 安装 WebRTC 防漏插件 + 使用 BROWSER=echo claude 手动复制授权链接安全完成首次登录。
```
