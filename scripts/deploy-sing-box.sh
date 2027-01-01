#!/usr/bin/env bash
# deploy-sing-box.sh - 在海外 Ubuntu/Debian 服务器上一键部署 sing-box
# VLESS + XTLS Vision + Reality 入站（默认 443），含 BBR 与 systemd 服务。
#
# 用法（在服务器上以 sudo 运行）：
#   sudo bash deploy-sing-box.sh
# 可选环境变量：
#   PORT=443                 入站端口
#   SNI=gateway.icloud.com   Reality 握手域名
#   SING_BOX_VERSION=1.14.13 钉住版本（不填则取官方最新版）
#   FORCE_REGENERATE=1       强制轮换 UUID 与密钥对（旧客户端全部失效）
#
# 幂等：已有配置时默认复用原凭证，重复运行不换 UUID。
# 凭证只写服务器本地 /etc/sing-box/（目录 700，文件 600），不要把输出贴到公开渠道。
set -euo pipefail

PORT="${PORT:-443}"
SNI="${SNI:-gateway.icloud.com}"
FORCE_REGENERATE="${FORCE_REGENERATE:-0}"
CONFIG_DIR="/etc/sing-box"
CONFIG_FILE="${CONFIG_DIR}/config.json"
CRED_FILE="${CONFIG_DIR}/credentials.env"
SERVICE_FILE="/etc/systemd/system/sing-box.service"

log() { printf '[deploy] %s\n' "$*"; }
die() { printf '[deploy] ERROR: %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "请用 sudo 运行：sudo bash deploy-sing-box.sh"
command -v apt-get >/dev/null 2>&1 || die "本脚本只支持 Ubuntu/Debian（apt）"

case "$(uname -m)" in
  x86_64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) die "不支持的架构：$(uname -m)" ;;
esac

log "1/5 开启 BBR"
modprobe tcp_bbr 2>/dev/null || true
printf 'tcp_bbr\n' > /etc/modules-load.d/tcp-bbr.conf
cat > /etc/sysctl.d/99-bbr.conf <<'EOF'
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
EOF
sysctl -p /etc/sysctl.d/99-bbr.conf >/dev/null 2>&1 || true
log "拥塞控制算法：$(sysctl -n net.ipv4.tcp_congestion_control 2>/dev/null || echo unknown)"

log "2/5 安装依赖"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y >/dev/null
apt-get install -y curl jq tar ufw ca-certificates >/dev/null

log "3/5 安装 sing-box（架构 ${ARCH}）"
if [ -n "${SING_BOX_VERSION:-}" ]; then
  TAG="v${SING_BOX_VERSION#v}"
else
  TAG="$(curl -fsSL https://api.github.com/repos/SagerNet/sing-box/releases/latest | jq -r .tag_name)"
fi
[ -n "$TAG" ] && [ "$TAG" != "null" ] || die "拿不到 sing-box 版本号，检查服务器出站网络"
VERSION="${TAG#v}"
CURRENT=""
if command -v sing-box >/dev/null 2>&1; then
  CURRENT="$(sing-box version 2>/dev/null | head -1 | awk '{print $NF}')"
fi
if [ "$CURRENT" = "$VERSION" ]; then
  log "sing-box ${VERSION} 已安装，跳过下载"
else
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  URL="https://github.com/SagerNet/sing-box/releases/download/${TAG}/sing-box-${VERSION}-linux-${ARCH}.tar.gz"
  log "下载 ${URL}"
  curl -fsSL "$URL" -o "${TMP_DIR}/sing-box.tar.gz"
  tar -xzf "${TMP_DIR}/sing-box.tar.gz" -C "$TMP_DIR"
  BIN="$(find "$TMP_DIR" -maxdepth 2 -name sing-box -type f | head -1)"
  [ -n "$BIN" ] || die "发布包里找不到 sing-box 二进制"
  install -m 0755 "$BIN" /usr/local/bin/sing-box
  rm -rf "$TMP_DIR"
  trap - EXIT
fi
sing-box version | head -1

log "4/5 生成或复用 Reality 凭证并写配置"
install -d -m 700 "$CONFIG_DIR"
if [ -f "$CRED_FILE" ] && [ "$FORCE_REGENERATE" != "1" ]; then
  # shellcheck disable=SC1090
  . "$CRED_FILE"
  log "复用已有凭证（UUID 不变，旧客户端继续可用）"
else
  if [ -f "$CONFIG_FILE" ] && [ "$FORCE_REGENERATE" = "1" ]; then
    cp "$CONFIG_FILE" "${CONFIG_FILE}.bak-$(date +%Y%m%d%H%M%S)"
    log "已备份旧配置，开始轮换凭证（旧客户端将全部失效）"
  fi
  KEYPAIR="$(sing-box generate reality-keypair)"
  PRIVATE_KEY="$(printf '%s\n' "$KEYPAIR" | awk '/PrivateKey:/{print $2}')"
  PUBLIC_KEY="$(printf '%s\n' "$KEYPAIR" | awk '/PublicKey:/{print $2}')"
  UUID="$(sing-box generate uuid)"
  SHORT_ID="$(sing-box generate rand --hex 8)"
  [ -n "$PRIVATE_KEY" ] && [ -n "$PUBLIC_KEY" ] && [ -n "$UUID" ] && [ -n "$SHORT_ID" ] \
    || die "凭证生成失败，检查 sing-box 版本输出格式"
  umask 077
  cat > "$CRED_FILE" <<EOF
UUID=${UUID}
PRIVATE_KEY=${PRIVATE_KEY}
PUBLIC_KEY=${PUBLIC_KEY}
SHORT_ID=${SHORT_ID}
EOF
  chmod 600 "$CRED_FILE"
fi

umask 077
cat > "$CONFIG_FILE" <<EOF
{
  "log": { "level": "info", "timestamp": true },
  "inbounds": [
    {
      "type": "vless",
      "tag": "vless-in",
      "listen": "0.0.0.0",
      "listen_port": ${PORT},
      "users": [ { "uuid": "${UUID}", "flow": "xtls-rprx-vision" } ],
      "tls": {
        "enabled": true,
        "server_name": "${SNI}",
        "reality": {
          "enabled": true,
          "handshake": { "server": "${SNI}", "server_port": 443 },
          "private_key": "${PRIVATE_KEY}",
          "short_id": [ "${SHORT_ID}" ]
        }
      }
    }
  ],
  "outbounds": [ { "type": "direct", "tag": "direct" } ]
}
EOF
chmod 600 "$CONFIG_FILE"
sing-box check -c "$CONFIG_FILE" || die "sing-box 配置校验失败，未启动服务"
log "配置校验通过"

log "5/5 注册 systemd 服务并启动"
cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=sing-box service
Documentation=https://sing-box.sagernet.org
After=network.target nss-lookup.target

[Service]
ExecStart=/usr/local/bin/sing-box run -c ${CONFIG_FILE}
Restart=on-failure
RestartSec=5s
LimitNOFILE=infinity
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable sing-box >/dev/null 2>&1
systemctl restart sing-box
sleep 2
systemctl is-active --quiet sing-box || die "sing-box 服务未运行，查 journalctl -u sing-box -n 50"

if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then
  ufw allow "${PORT}/tcp" >/dev/null 2>&1 || true
  ufw allow 22/tcp >/dev/null 2>&1 || true
  log "ufw 已放行 ${PORT}/tcp 与 22/tcp（云安全组仍需在控制台单独放行）"
fi

PUBLIC_IP="$(curl -fsS --max-time 10 https://api.ipify.org || curl -fsS --max-time 10 https://ifconfig.me || echo unknown)"

echo "=========================================================="
echo "DEPLOY_SUCCESS"
echo "PUBLIC_IP=${PUBLIC_IP}"
echo "PORT=${PORT}"
echo "UUID=${UUID}"
echo "PUBLIC_KEY=${PUBLIC_KEY}"
echo "SHORT_ID=${SHORT_ID}"
echo "SNI=${SNI}"
echo "=========================================================="
echo "以上是节点凭证，只交付给账号本人，不要贴到公开渠道或提交进仓库。"
