#!/bin/bash
# Read-only check for Clash Party on macOS.
set -eu
base="${1:-$HOME/Library/Application Support/mihomo-party}"
pid=$(pgrep -u "$(id -u)" -x 'Clash Party') || { echo "未找到运行中的 Clash Party" >&2; exit 1; }
sock="/tmp/mihomo-party-$(id -u)-$pid.sock"
[ -S "$sock" ] || { echo "未找到当前进程的控制套接字，请核对客户端版本和路径" >&2; exit 1; }
ruby -ryaml -e '
  ARGV.each do |file|
    data = YAML.safe_load(File.read(file), permitted_classes: [Symbol], aliases: true)
    abort "#{file} 的 ipv6 或 dns.ipv6 未明确关闭" unless data["ipv6"] == false && data.dig("dns", "ipv6") == false
    puts "#{File.basename(file)} IPv6 检查通过"
  end
' "$base/mihomo.yaml" "$base/work/config.yaml"
curl -q --noproxy '*' -fsS --max-time 5 --unix-socket "$sock" http://localhost/configs |
ruby -rjson -e '
  data = JSON.parse(STDIN.read)
  abort "内核 IPv6 未确认关闭" unless data["ipv6"] == false
  puts "内核 IPv6 已关闭，TUN=#{data.dig("tun","enable")}，模式=#{data["mode"]}"
'
