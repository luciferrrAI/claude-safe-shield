#!/usr/bin/env bash
set -euo pipefail

# 用法:
#   安装/更新保险丝: bash install_ip_fuse.sh <EXPECTED_IP> [REAL_CLAUDE_PATH]
#   卸载恢复原状:     bash install_ip_fuse.sh --uninstall

WRAPPER_DIR="$HOME/bin"
WRAPPER_PATH="$WRAPPER_DIR/claude"

if [[ "${1:-}" == "--uninstall" ]]; then
  if [[ -f "$WRAPPER_PATH" ]]; then
    rm -f "$WRAPPER_PATH"
    echo "✅ 已移除 Claude IP 保险丝: $WRAPPER_PATH"
  else
    echo "ℹ️ 未检测到已安装的保险丝 ($WRAPPER_PATH)"
  fi
  exit 0
fi

EXPECTED_IP="${1:-}"
if [[ -z "$EXPECTED_IP" ]]; then
  echo "❌ 用法错误: 请传入预期的固定出口 IP，例如:" >&2
  echo "   bash $0 203.0.113.88" >&2
  exit 1
fi

# 自动查找真实的 claude CLI 路径（跳过 ~/bin/claude 本身）
REAL_CLAUDE="${2:-}"
if [[ -z "$REAL_CLAUDE" ]]; then
  if [[ -x "$HOME/.local/bin/claude" ]]; then
    REAL_CLAUDE="$HOME/.local/bin/claude"
  else
    while IFS= read -r candidate; do
      if [[ -n "$candidate" && "$candidate" != "$WRAPPER_PATH" && -x "$candidate" ]]; then
        REAL_CLAUDE="$candidate"
        break
      fi
    done < <(which -a claude 2>/dev/null || true)
  fi
fi

if [[ -z "$REAL_CLAUDE" || ! -x "$REAL_CLAUDE" ]]; then
  echo "❌ 未找到已安装的官方 claude CLI，请先安装官方 Claude Code:" >&2
  echo "   curl -fsSL https://claude.ai/install.sh | bash" >&2
  exit 1
fi

mkdir -p "$WRAPPER_DIR"

cat > "$WRAPPER_PATH" <<EOF
#!/usr/bin/env bash
REAL_CLAUDE="$REAL_CLAUDE"
EXPECTED_IP="$EXPECTED_IP"

# 允许 --version / --help 直接放行，避免 Orca 等工作台扫描版本时卡顿
case "\${1:-}" in
  --version|-v|--help|-h)
    exec "\$REAL_CLAUDE" "\$@"
    ;;
esac

# 双探针 + 自动重试，防止单个测速接口偶发抽风误拦
PROBES=("https://api.ipify.org" "https://ipinfo.io/ip")
CURRENT_IP=""

for attempt in 1 2; do
  for url in "\${PROBES[@]}"; do
    ip=\$(curl -s --http1.1 --max-time 6 "\$url" 2>/dev/null | tr -d '[:space:]')
    if [[ "\$ip" == "\$EXPECTED_IP" ]]; then
      exec "\$REAL_CLAUDE" "\$@"
    elif [[ -n "\$ip" ]]; then
      CURRENT_IP="\$ip"
      break 2
    fi
  done
  sleep 0.5
done

echo "" >&2
echo "⛔ [Claude IP 保险丝已拦截]" >&2
echo "   预期固定出口 IP: \$EXPECTED_IP" >&2
echo "   当前实际出口 IP: \${CURRENT_IP:-获取失败/无网络}" >&2
echo "   请检查代理软件是否正在运行，以及「规则」模式与「虚拟网卡(TUN)」是否已开启！" >&2
echo "" >&2
exit 1
EOF

chmod +x "$WRAPPER_PATH"

# 幂等写入 PATH 到 shell 配置文件（同时覆盖交互终端与 GUI 登录 Shell）
ensure_path_in_rc() {
  local rc_file="$1"
  if [[ -f "$rc_file" ]] && grep -q 'HOME/bin' "$rc_file" 2>/dev/null; then
    return 0
  fi
  {
    echo ""
    echo "# Claude Safe Shield IP 保险丝优先路径"
    echo 'export PATH="$HOME/bin:$PATH"'
  } >> "$rc_file"
}

ensure_path_in_rc "$HOME/.zshrc"
ensure_path_in_rc "$HOME/.zprofile"
if [[ -f "$HOME/.bashrc" ]]; then
  ensure_path_in_rc "$HOME/.bashrc"
fi

echo "✅ Claude IP 保险丝安装完成！"
echo "   保险丝路径: $WRAPPER_PATH"
echo "   真实二进制: $REAL_CLAUDE"
echo "   锁定出口IP: $EXPECTED_IP"
