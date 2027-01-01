# overseas-node-skill · 海外服务器自建节点

把一台纯海外云服务器做成个人专属代理节点（俗称自建机场）的 Agent Skill：优先 **AWS Lightsail**（东京/新加坡/美西），Ubuntu/Debian + sing-box + VLESS + Reality，SSH 密钥部署，Shadowrocket 与 Clash Verge 双端交付，带连通性与账单验收。

适合：想自己掌控节点、算清每月账、让 Agent 按标准化流程代部署的人。不适合：对外售卖节点、运营公共机场。

## 包含什么

- `SKILL.md`：全流程工作流（选购 → 安全组 → SSH → 部署 → 双端交付 → 验收 → 运维拆除）与红线
- `scripts/deploy-sing-box.sh`：服务器一键部署，幂等，BBR + sing-box + Reality + systemd，凭证文件 600 权限
- `scripts/make-client-configs.py`：生成 Shadowrocket vless 链接与 Clash Verge YAML（输出 600 权限）
- `references/aws-lightsail.md`：AWS 套餐、地域、流量包与账单护栏（官方价格核对记录）
- `references/clients-and-rules.md`：双端导入步骤与分流规则为什么这样写
- `references/troubleshooting.md`：连不上、慢、流量烧得快、SSH 登不上、账单异常、IP 被干扰的排查顺序

## 默认方案

| 项 | 默认 | 说明 |
| --- | --- | --- |
| 厂商 | Amazon AWS Lightsail | 纯海外，打包价加流量包，账单可预测；不用 EC2 按量出站 |
| 地域 | 东京 | 延迟优先；大流量备用美西俄勒冈，超额单价最低 |
| 套餐 | $12/月，2 vCPU / 2 GB / 60 GB / 3 TB 流量 | 预算版 $7/月，1 GB / 2 TB |
| 系统 | Ubuntu 24.04 LTS | 不要 Windows |
| 协议 | sing-box，VLESS + XTLS Vision + Reality，TCP 443 | 部署脚本自动生成凭证 |
| 客户端 | Shadowrocket（手机）+ Clash Verge Rev（电脑） | 一键生成两份配置 |

价格为 2026-12-17 AWS 官方定价页口径，下单前请在控制台复核当日价格。香港等地域流量包减半，细节见 references。

## 快速开始

1. 在 AWS 控制台建好 Lightsail 实例（东京、Ubuntu 24.04、$12 档），安全组放行 TCP 443 全网、TCP 22 只放行你自己的 IP/32，并先设好预算告警。账号、绑卡、验证码由你本人完成。
2. SSH 能免密登录后，把部署脚本传上服务器运行：

```bash
scp scripts/deploy-sing-box.sh <你的SSH别名>:/tmp/
ssh <你的SSH别名> 'sudo bash /tmp/deploy-sing-box.sh'
```

3. 脚本输出 `DEPLOY_SUCCESS` 与节点参数后，在本地生成客户端配置：

```bash
python3 scripts/make-client-configs.py \
  --server <公网IP> --uuid <UUID> \
  --public-key <PUBLIC_KEY> --short-id <SHORT_ID> \
  --name 专属节点
```

4. 手机导入 `node-client/shadowrocket.txt` 里的链接，电脑把 `node-client/clash.yaml` 粘进 Clash Verge 本地配置。按 SKILL.md 的验收清单逐项测海外、国内、延迟与账单。

重复运行部署脚本不会换 UUID，旧客户端继续可用。确需轮换凭证时用 `FORCE_REGENERATE=1` 重跑，并重新生成交付两份客户端配置。

## 安全说明

- 仓库里没有任何服务器 IP、UUID、密钥或链接。部署脚本在服务器本地生成凭证，只写 `/etc/sing-box/`（目录 700，文件 600）。
- 生成的客户端配置含凭证，脚本已设 600 权限；`.gitignore` 已排除输出目录、.env、.pem 等文件，请勿强制提交。
- SSH 22 端口只放行你自己的 IP/32，不要长期全网开放。
- 本项目只提供个人自用节点的标准化流程。请自行核对所在地法律法规与云厂商服务条款，不要用于对外售卖或公共共享。

## 版本

v1.0（2027-01-01）：首版。流程原型来自作者的飞书 SOP《自建专属高速节点全链路标准化 SOP》，本版改为纯海外厂商优先（AWS Lightsail 默认），部署脚本增加架构识别、凭证复用与权限收紧。
