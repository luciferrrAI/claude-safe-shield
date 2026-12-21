# 代理覆写标准模板与实战避坑手册

本文档提供 **Clash Party（Mihomo Party）/ Clash Verge Rev（Mihomo 内核）** 与 **Surge** 的标准覆写模板。

---

## 一、Clash Party / Clash Verge Rev 全局 JavaScript 覆写模板

> **为什么推荐 JavaScript 全局覆写？**
> 不会修改原始机场订阅文件，订阅更新后仍需复核最终配置；且能自动兼容不同机场的策略组名称。

### 场景 A：固定节点本机可直连（如自建 VPS / 直连专线）—— 最稳推荐

将以下脚本中的 `claudeExit` 替换为用户自己的节点参数（支持 `vless` / `ss` / `trojan` / `vmess` / `socks5` / `http`）：

```javascript
function main(config) {
  config.proxies = config.proxies || [];
  config["proxy-groups"] = config["proxy-groups"] || [];
  config.rules = config.rules || [];

  // 1. 添加用户的干净固定出口节点（按实际协议填写）
  const claudeExit = {
    name: "Claude-固定出口",
    type: "vless", // 或 socks5 / ss / trojan
    server: "YOUR_EXIT_SERVER_IP",
    port: 443,
    uuid: "YOUR_UUID",
    network: "tcp",
    tls: true,
    udp: true,
    // 若为 Reality / SOCKS5 等按实际参数补充
  };
  config.proxies.push(claudeExit);

  // 2. 双保险：若原订阅存在 ClaudeAI 分组，将其首位也锁到固定出口
  for (const group of config["proxy-groups"]) {
    if (/claude/i.test(group.name) && Array.isArray(group.proxies)) {
      group.proxies = [
        "Claude-固定出口",
        ...group.proxies.filter((p) => p !== "Claude-固定出口"),
      ];
    }
  }

  // 3. 顶层规则锁死 Claude 全家桶 + 登录人机验证 + 保险丝双探针
  const claudeRules = [
    "DOMAIN-SUFFIX,anthropic.com,Claude-固定出口",
    "DOMAIN-SUFFIX,claude.ai,Claude-固定出口",
    "DOMAIN-SUFFIX,claude.com,Claude-固定出口",
    "DOMAIN-SUFFIX,claudeusercontent.com,Claude-固定出口",
    // 防网页登录报 Couldn't verify your browser（保持验证码与主站同一出口 IP）
    "DOMAIN-SUFFIX,hcaptcha.com,Claude-固定出口",
    "DOMAIN-SUFFIX,challenges.cloudflare.com,Claude-固定出口",
    // 启动前 IP 保险丝专用双探针（勿删）
    "DOMAIN,api.ipify.org,Claude-固定出口",
    "DOMAIN,ipinfo.io,Claude-固定出口",
  ];
  config.rules = [...claudeRules, ...config.rules];

  // 3.5 防纯自建单节点配置缺少国内规则导致开启 TUN 后刷抖音/微信偷跑 VPS 流量
  const hasCnRule = config.rules.some((r) => /GEOIP,CN|GEOSITE,cn|ChinaMax/i.test(r));
  if (!hasCnRule) {
    const matchIdx = config.rules.findIndex((r) => /^MATCH,/i.test(r));
    const cnRules = ["GEOSITE,cn,DIRECT", "GEOIP,CN,DIRECT,no-resolve"];
    if (matchIdx >= 0) {
      config.rules.splice(matchIdx, 0, ...cnRules);
    } else {
      config.rules.push(...cnRules);
    }
  }

  // 4. 关闭 IPv6（堵死国内原生 IPv6 侧漏 + 防止无 IPv6 路由器下豆包等国内网站断连）并防海外 DNS 劫持
  config.ipv6 = false;
  config.dns = config.dns || {};
  config.dns.ipv6 = false;
  config.dns["enhanced-mode"] = "fake-ip";
  config.dns["respect-rules"] = true;
  config.dns.nameserver = [
    "https://1.1.1.1/dns-query",
    "https://8.8.8.8/dns-query",
  ];
  if (
    !Array.isArray(config.dns["proxy-server-nameserver"]) ||
    config.dns["proxy-server-nameserver"].length === 0
  ) {
    config.dns["proxy-server-nameserver"] = [
      "https://223.5.5.5/dns-query",
      "https://doh.pub/dns-query",
    ];
  }

  return config;
}
```

---

### 场景 B：静态住宅 SOCKS5/HTTP 落地（国内直连不通，必须经机场前置中转的链式代理）

只需在 `claudeExit` 上增加 `"dialer-proxy": "Claude-前置中转"`，并插入一个过滤掉机场假节点（如“剩余流量”“到期”“官网”“客服”）的 `Claude-前置中转` 策略组：

```javascript
  // 过滤机场常见的提示性假节点，避免默认选中第 1 条假节点导致断网
  const fakePattern = /流量|到期|官网|客服|防走失|套餐|重置|网址/;
  const frontProxies = config.proxies
    .map((p) => p.name)
    .filter((name) => name && !fakePattern.test(name));

  claudeExit["dialer-proxy"] = "Claude-前置中转";

  config["proxy-groups"].unshift({
    name: "Claude-前置中转",
    type: "select",
    proxies: frontProxies.length > 0 ? frontProxies : ["DIRECT"],
  });
```

> **实战高频坑提醒**：
> 许多商业机场节点会屏蔽高位非标端口（如 `12382`、`20000+`）或禁止套娃转发，表现为开启 `dialer-proxy` 后测速全部 `Timeout`。
> - 排查方法：用 `nc -zv -G 5 <落地IP> <端口>` 测试本机是否能直连落地端口；
> - 若本机直连秒通，直接去掉 `dialer-proxy` 采用**场景 A（精准分流直连）**；
> - 若落地为静态住宅代理必须走前置中转，建议将落地端口换为 `443` / `8443` 等常规端口，或在 `Claude-前置中转` 中切换不封端口的专线节点。

---

## 二、Surge（macOS）配置片段

```ini
[Proxy]
# 若本机可直连落地，去掉末尾的 underlying-proxy=... 即可
Claude-固定出口 = socks5, YOUR_EXIT_SERVER_IP, PORT, username=USER, password=PASS, underlying-proxy=你的前置策略组

[Rule]
DOMAIN-SUFFIX,anthropic.com,Claude-固定出口
DOMAIN-SUFFIX,claude.ai,Claude-固定出口
DOMAIN-SUFFIX,claude.com,Claude-固定出口
DOMAIN-SUFFIX,claudeusercontent.com,Claude-固定出口
DOMAIN-SUFFIX,hcaptcha.com,Claude-固定出口
DOMAIN-SUFFIX,challenges.cloudflare.com,Claude-固定出口
DOMAIN,api.ipify.org,Claude-固定出口
DOMAIN,ipinfo.io,Claude-固定出口
```
开启 Surge 的 **增强模式（Enhanced Mode）** 即可接管终端与 Orca 子进程。

## 持久化与重启验收

适用于 macOS Clash Party。以下脚本从 Skill 根目录运行，依赖 Ruby 和 curl。默认配置目录为 `~/Library/Application Support/mihomo-party`，可将实际目录作为脚本第一个参数。

1. **先诊断**。运行 `bash scripts/check_party_ipv6.sh`。对照故障时间、应用进程、目标域名解析地址与内核日志中的 IPv6 `no route to host`，再用 IPv4 对照测试。仅有 AAAA 记录不能证明连接失败。若检查通过且无对应错误，继续排查 DNS、分流和浏览器。
2. **修复配置来源**。获准修复后，备份 `mihomo.yaml` 和待改的覆写文件。告知代理会短暂中断，正常退出 Clash Party，确认主进程退出后重新读取文件。保留其他字段，将基础配置和启用的全局覆写中的顶层 `ipv6` 与 `dns.ipv6` 均设为布尔值 `false`。核对差异，避免新增重复键。不要直接修改自动生成的 `work/config.yaml`。
3. **重新启动并验收**。启动 Clash Party，等待内核就绪后再次运行脚本。它检查基础配置、生成配置及当前进程控制接口的顶层 IPv6 状态。核对 TUN 和分流模式保持原值。若检查失败，复核配置合并顺序、覆写绑定和实际控制接口路径。若启动失败，退出后恢复备份并重新启动。
4. **复测原故障**。运行 `curl --noproxy '*' -4 -sSL --max-time 10 -o /dev/null -w '%{http_code} %{remote_ip}\n' https://www.douyin.com/`，再去掉 `-4` 对照。两次请求仍可能经 TUN。结合日志确认国内直连，并复测原浏览器页面。HTTP 200 仅说明该请求成功。软件升级、切换订阅或重新生成配置后再次执行检查。
