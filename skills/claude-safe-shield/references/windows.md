# Windows 原生版安装和验收

适用于 Windows 10/11 的 Windows PowerShell 5.1 或 PowerShell 7。使用普通用户账户，先按 [Claude Code 官方说明](https://code.claude.com/docs/en/setup) 安装原生 claude.exe，确认系统有 curl.exe。WSL2 内的 Linux CLI 使用原有 Bash 方案。

## 1. 配置网络

先确认用户的固定出口 IPv4。在 Clash Party 或 Clash Verge Rev 中按[覆写模板](clash-override-templates.md)将 Claude 和两个探针域名放入同一出口策略，国内网站直连。备份后启用规则模式和 TUN。若需关闭 IPv6，在客户端全局配置和覆写中同时关闭 ipv6、dns.ipv6，重启后核对生成配置与连接日志。不要运行 Mac 专用检测脚本，也不要禁用 Windows 网络适配器。

在目标 PowerShell 分别执行以下命令，确认两者都返回预期地址。若不一致，先排查规则、系统代理和 TUN，再登录。

```powershell
curl.exe -q -4 -fsS --max-time 6 https://api.ipify.org
curl.exe -q -4 -fsS --max-time 6 https://ipinfo.io/ip
```

## 2. 安装、更新、卸载

在[下载的仓库](https://github.com/luciferrrAI/claude-safe-shield/archive/refs/heads/main.zip)解压后的根目录运行。若已单独安装 Skill，则从 Skill 目录直接进入 scripts。先检查脚本内容。若组织策略禁止脚本或加载配置文件，请联系管理员。

```powershell
cd .\skills\claude-safe-shield\scripts
.\install_ip_fuse.ps1 -ExpectedIP (Read-Host '输入固定出口 IPv4')
```

找不到程序时追加 `-ClaudePath 'D:\Tools\claude.exe'`。更换 IP 或程序路径时重新运行。安装器备份已有的当前用户、当前宿主配置文件，在末尾加载检查函数，不修改系统 PATH。重开同一种终端后执行：

```powershell
Get-Command claude | Select-Object CommandType,Name
claude --version
```

第一项必须显示 Function。单独查询版本或帮助跳过探针。用 `claude` 正常启动时核对连接日志，任一探针失败或不匹配会阻止启动。探针只验证启动时的网络路径，无法保证后续流量。PowerShell 5.1、7 及不同宿主需分别安装。CMD、直接调用 claude.exe、使用 -NoProfile 的进程和直接启动 CLI 的 GUI 不受保护。

卸载时回到同一 scripts 目录执行以下命令，再关闭旧终端。手动添加的代理和隐私规则需另行恢复。

```powershell
.\install_ip_fuse.ps1 -Uninstall
```

## 3. 隐私配置

安装器只安装启动检查。配置 Skill 时先备份并读取用户的 `$HOME\.claude\settings.json`，如设置了 CLAUDE_CONFIG_DIR 则使用实际配置目录。将下列项目去重合并到 permissions.deny，保留其他字段和规则，解析并验证写回的 JSON。在 Claude Code 的 /permissions 中复核。

```json
[
  "Read(~/.ssh/**)", "Read(~/.aws/**)", "Read(~/.gnupg/**)",
  "Read(~/AppData/Local/Google/Chrome/User Data/**)",
  "Read(~/AppData/Local/Microsoft/Edge/User Data/**)",
  "Read(~/AppData/Roaming/Mozilla/Firefox/Profiles/**)",
  "Read(**/.env)", "Read(**/.env.*)"
]
```

这些规则限制 Read 工具，不能隔离所有子进程。原生 Windows 不支持 [Claude Code Bash 沙盒](https://code.claude.com/docs/en/sandboxing)，需要该功能时使用 WSL2。不要宣称已启用原生系统隔离。
