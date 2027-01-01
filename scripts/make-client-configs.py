#!/usr/bin/env python3
"""从节点参数生成 Shadowrocket 链接与 Clash Verge 配置。

用法：
  python3 make-client-configs.py \
    --server <公网IP> --uuid <UUID> --public-key <PUBLIC_KEY> \
    --short-id <SHORT_ID> [--port 443] [--sni gateway.icloud.com] \
    [--name 专属节点] [--out-dir ./node-client]

输出目录里生成 shadowrocket.txt 与 clash.yaml，两者都含节点凭证，
文件权限会被设为 600。不要把输出提交进仓库或发到公开渠道。
"""
import argparse
import os
import sys
import urllib.parse

CLASH_TEMPLATE = """mixed-port: 7897
allow-lan: false
mode: rule
log-level: info
ipv6: false

dns:
  enable: true
  listen: 0.0.0.0:1053
  ipv6: false
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  fake-ip-filter:
    - "*.lan"
    - "*.local"
    - "*.arpa"
    - "localhost.ptlogin2.qq.com"
    - "*.msftncsi.com"
    - "www.msftconnecttest.com"
    - "*.trafficmanager.net"
  default-nameserver:
    - 223.5.5.5
    - 119.29.29.29
  nameserver:
    - 223.5.5.5
    - 119.29.29.29
  proxy-server-nameserver:
    - 223.5.5.5
    - 119.29.29.29
  fallback:
    - https://dns.google/dns-query
    - https://1.1.1.1/dns-query
  fallback-filter:
    geoip: true
    geoip-code: CN
    ipcidr:
      - 240.0.0.0/4
      - 0.0.0.0/32

proxies:
  - name: "{name}"
    type: vless
    server: {server}
    port: {port}
    uuid: {uuid}
    network: tcp
    tls: true
    udp: true
    flow: xtls-rprx-vision
    servername: {sni}
    client-fingerprint: chrome
    reality-opts:
      public-key: {public_key}
      short-id: {short_id}

proxy-groups:
  - name: 节点选择
    type: select
    proxies:
      - "{name}"
      - DIRECT

rules:
  - IP-CIDR,{server}/32,DIRECT,no-resolve
  - GEOIP,private,DIRECT,no-resolve
  - IP-CIDR,10.0.0.0/8,DIRECT,no-resolve
  - IP-CIDR,172.16.0.0/12,DIRECT,no-resolve
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN-SUFFIX,dl.google.com,DIRECT
  - DOMAIN-SUFFIX,apple.com,DIRECT
  - DOMAIN-SUFFIX,microsoft.com,DIRECT
  - DOMAIN-SUFFIX,x.com,节点选择
  - DOMAIN-SUFFIX,twitter.com,节点选择
  - DOMAIN-SUFFIX,t.co,节点选择
  - DOMAIN-SUFFIX,twimg.com,节点选择
  - DOMAIN-SUFFIX,github.com,节点选择
  - DOMAIN-SUFFIX,githubusercontent.com,节点选择
  - DOMAIN-SUFFIX,cn,DIRECT
  - DOMAIN-SUFFIX,com.cn,DIRECT
  - DOMAIN-SUFFIX,gov.cn,DIRECT
  - DOMAIN-SUFFIX,edu.cn,DIRECT
  - DOMAIN-KEYWORD,baidu,DIRECT
  - DOMAIN-KEYWORD,tencent,DIRECT
  - DOMAIN-KEYWORD,alibaba,DIRECT
  - DOMAIN-KEYWORD,alipay,DIRECT
  - DOMAIN-KEYWORD,taobao,DIRECT
  - DOMAIN-KEYWORD,jd,DIRECT
  - DOMAIN-KEYWORD,bilibili,DIRECT
  - DOMAIN-KEYWORD,weibo,DIRECT
  - DOMAIN-KEYWORD,feishu,DIRECT
  - GEOSITE,cn,DIRECT
  - GEOIP,CN,DIRECT
  - MATCH,节点选择
"""


def write_private(path: str, content: str) -> None:
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as fh:
        fh.write(content)
    os.chmod(path, 0o600)


def main() -> int:
    parser = argparse.ArgumentParser(description="生成 Shadowrocket 链接与 Clash 配置")
    parser.add_argument("--server", required=True, help="服务器公网 IP")
    parser.add_argument("--uuid", required=True)
    parser.add_argument("--public-key", required=True)
    parser.add_argument("--short-id", required=True)
    parser.add_argument("--port", type=int, default=443)
    parser.add_argument("--sni", default="gateway.icloud.com")
    parser.add_argument("--name", default="专属节点")
    parser.add_argument("--out-dir", default="./node-client")
    args = parser.parse_args()

    query = urllib.parse.urlencode(
        {
            "encryption": "none",
            "flow": "xtls-rprx-vision",
            "security": "reality",
            "sni": args.sni,
            "fp": "chrome",
            "pbk": args.public_key,
            "sid": args.short_id,
            "type": "tcp",
        }
    )
    link = (
        f"vless://{args.uuid}@{args.server}:{args.port}?{query}"
        f"#{urllib.parse.quote(args.name)}"
    )
    clash = CLASH_TEMPLATE.format(
        name=args.name,
        server=args.server,
        port=args.port,
        uuid=args.uuid,
        sni=args.sni,
        public_key=args.public_key,
        short_id=args.short_id,
    )

    os.makedirs(args.out_dir, exist_ok=True)
    write_private(os.path.join(args.out_dir, "shadowrocket.txt"), link + "\n")
    write_private(os.path.join(args.out_dir, "clash.yaml"), clash)
    print(f"已生成 {args.out_dir}/shadowrocket.txt 与 {args.out_dir}/clash.yaml")
    print("两份文件都含节点凭证（权限 600），只交付给账号本人，不要提交进仓库。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
