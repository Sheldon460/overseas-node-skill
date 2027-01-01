---
name: overseas-node-skill
description: 把一台纯海外云服务器做成个人专属代理节点（俗称自建机场）的全流程：优先 AWS Lightsail（东京/新加坡/美西），Ubuntu/Debian + sing-box + VLESS + Reality，SSH 密钥部署，Shadowrocket 与 Clash Verge 双端交付，连通性与账单验收。触发场景：用户说海外服务器做机场、自建节点、买 AWS 服务器搭节点、sing-box Reality 部署、Shadowrocket/Clash 节点配置、节点连不上或流量账单异常。不用于对外售卖节点或运营公共机场，不用于绕过云厂商服务条款。
---

# 海外服务器自建节点（overseas-node-skill）

把一台海外云服务器做成个人或小团队专属节点：选购 → 安全组 → SSH 免密 → Agent 远程部署 sing-box（VLESS + XTLS Vision + Reality，443 端口）→ 手机/电脑双端交付 → 验收。默认路线是 **AWS Lightsail 东京**，理由是纯海外厂商、流量包打包计价、账单可预测。

版本：v1.0（2027-01-01）。部署脚本在 `scripts/deploy-sing-box.sh`，客户端配置生成在 `scripts/make-client-configs.py`，AWS 细节、客户端规则、排障分别在 `references/`。

## 红线（先讲清，再开工）

- **用途边界**：只做个人或小团队自用节点。用户要对外售卖、开公共机场、共享给陌生人时，停下说明本 skill 不覆盖，并提醒其自行核对所在地法律法规与云厂商服务条款。不要替用户判断其用途是否合法，给出需要核对的事项即可。
- **账号与付款永远是用户本人的事**：注册云账号、绑卡、身份验证、验证码整段交还用户亲自完成。绝不索要密码、卡号、CVV、验证码，也不要让用户把这些发进聊天。
- **凭证绝不外泄**：节点 UUID、Reality 私钥/公钥、short-id、vless 链接、订阅链接、服务器 IP 与 SSH 私钥，都不写进记忆、普通文件、仓库、日志或公开渠道。服务器上只存 `/etc/sing-box/config.json` 与 `/etc/sing-box/credentials.env`，两者权限 600，目录 700。交付时只给用户本人，并提醒他不要转发。
- **先算账，再建机**：任何付费实例创建前，先报清月费、流量包、超额单价、静态 IP 等附加费，并让用户确认。预算告警只发邮件，不会自动停机，必须明说。
- **破坏性操作先确认**：删实例、删静态 IP、删快照、重装系统、轮换节点凭证（会让旧客户端全部失效）之前，先复述影响，等用户明确确认。
- **价格与规格以官方页面当日为准**：本文价格核对于 2026-12-17 的 AWS 官方定价页，超过 3 个月或用户要下单时，先复核官方页面，不要凭本文数字直接承诺。

## 默认方案（用户不反对就按它走，改编号按改后的走）

- **厂商**：Amazon AWS，产品选 Lightsail，不选 EC2。Lightsail 是打包价加流量包，EC2 出站按 GB 计量，个人节点容易账单失控；只有用户已有 EC2 免费额度或明确要求时才走 EC2，并单独算出站账。
- **地域**：东京（Asia Pacific Tokyo）优先，延迟通常最低；新加坡、首尔次之；大流量下载备用选美西俄勒冈（US West Oregon），超额单价最低但延迟高。香港地域流量包只有一半，默认不选。
- **套餐**：Lightsail 通用型公网 IPv4 套餐，默认 **$12/月档（2 vCPU、2 GB 内存、60 GB SSD、3 TB 流量）**；预算优先可降到 $7/月档（1 GB、2 TB）；0.5 GB 的 $5 档能跑但余量小，只作极致省钱选项。东京超额流量约 $0.14/GB，美西约 $0.09/GB，超额只收出站。
- **系统**：Ubuntu 24.04 LTS（或 Debian 12）。不要 Windows：内存占用大且无原生 BBR。架构选 x86_64 或 arm64 均可，部署脚本自动识别。
- **端口**：节点走 TCP 443；SSH 走 TCP 22 且只放行用户当前出口 IP 的 /32，不要把 22 对全网开放。

## 第一阶段：采购与账单护栏（AWS Lightsail）

1. 让用户本人登录 AWS 控制台，确认登录的是他要付费的那个账号，不要默认浏览器现有会话的身份。
2. 先设预算告警再建实例：AWS Billing 里建月度预算（建议先设 $15 或用户确认的上限），阈值 50%/90%/100% 邮件提醒。明说告警不会自动停机。
3. 进 Lightsail 控制台选地域（默认东京），创建实例：Linux/Unix，Ubuntu 24.04 LTS，套餐按默认方案选带公网 IPv4 的通用型。不要选 IPv6-only 套餐，客户端与 Reality 入站都依赖公网 IPv4 可达。
4. SSH 密钥二选一：让 Lightsail 新建密钥对并下载 .pem（提醒用户 .pem 只下载一次、妥善保存、权限设 600），或导入用户已有公钥（`cat ~/.ssh/id_ed25519.pub` 的输出）。私钥永远不进聊天、不进仓库。
5. 实例建好后先记四件事再继续：公网 IP、地域、套餐、系统版本。静态 IP 在 Lightsail 挂载期间不额外收费，未挂载超过 1 小时按小时收费；不需要固定 IP 时不要单独留一个闲置静态 IP。
6. 其他纯海外厂商只作备选，顺序为 GCP、Oracle Cloud、Azure、Hetzner、Vultr、DigitalOcean。换厂商时逐项复核官方当日的流量包、超额单价、地域与退款/删除规则，不要套用 AWS 的数字。中国厂商的海外地域（如腾讯云、阿里云国际、UCloud）只在用户明确指定时才用，并说明这与“纯海外优先”的默认选择不同。

## 第二阶段：安全组与 SSH 免密

1. 在 Lightsail 实例的 Networking/防火墙里加规则：TCP 443 来源 0.0.0.0/0；TCP 22 来源只填用户当前出口 IP/32。用户出口 IP 会变时，提醒他 IP 变了要回来改这条规则，不要图省事改成全网放行。
2. 本地 SSH 别名写入 `~/.ssh/config`（Host 名自定，HostName 填公网 IP，User 在 Ubuntu 镜像通常为 ubuntu，IdentityFile 指向私钥路径，ServerAliveInterval 60）。
3. 先实测 `ssh <别名>` 能免密登录再部署。登不上先查安全组 22 规则、用户名、私钥权限（600），不要反复重装系统试错。

## 第三阶段：远程部署 sing-box

1. 把 `scripts/deploy-sing-box.sh` 传到服务器后以 sudo 运行。脚本做五件事：开启 BBR、装依赖、按架构下载 sing-box 官方发布包、生成或复用 Reality 凭证并写配置、注册 systemd 服务并自检。
2. 脚本是幂等的：已有配置时默认复用原 UUID 与密钥对，重复运行不会让已交付的客户端失效。只有用户明确要轮换凭证时才加 `FORCE_REGENERATE=1`，并提前告知旧链接与旧 Clash 配置全部作废、需要重新交付。
3. 可调参数走环境变量：`PORT`（默认 443）、`SNI`（默认 gateway.icloud.com）、`SING_BOX_VERSION`（默认取官方最新版，生产环境建议钉一个已验证版本）、`NODE_NAME`（客户端显示名）。
4. 脚本结束必须看到 `DEPLOY_SUCCESS` 与服务 active、端口监听、配置校验通过三项证据才算部署完成。只看到脚本跑完不算，要回读 `systemctl status sing-box` 与监听端口。
5. 脚本输出的 UUID、公钥、short-id 是凭证：只用于下一步生成客户端配置并交付用户本人，不复述到公开渠道，不写进任何仓库文件。

## 第四阶段：双端交付

1. 在本地运行 `scripts/make-client-configs.py`，参数填服务器 IP、UUID、公钥、short-id、SNI 与节点名，生成两份交付物：Shadowrocket 用的 `vless://` 链接，以及 Clash Verge 用的 YAML 配置。生成文件含凭证，脚本会把输出文件权限设为 600；交付后提醒用户不要把文件传到公开网盘或群聊。
2. 手机端：复制 vless 链接，打开 Shadowrocket 按提示保存，选中节点并打开连接开关，确认状态栏出现 VPN 标志。
3. 电脑端：Clash Verge 新建本地配置，把生成的 YAML 全文粘贴保存，启用该配置并打开系统代理。生成的规则已包含三条关键项：节点服务器自身 IP 强制直连防 TUN 死锁、国内域名与 IP 直连保护流量、其余走节点。
4. 开 TUN 模式时提醒用户把 Clash Verge 堆栈设为 mixed，长连接应用更稳。

## 第五阶段：验收（逐项过，不过不交付）

- 海外连通：浏览器打开 google.com 与 x.com 正常，无验证码死循环。
- 国内直连：打开 bilibili.com、baidu.com 秒开，且确认走的是直连、不吃服务器流量。
- 延迟：客户端测速东京节点通常在 50 到 90ms 量级，美西节点明显更高；数字只作参考，以用户本地网络实测为准，不要承诺固定延迟。
- 服务端：sing-box 服务 active 且开机自启，443 监听正常，重启实例后节点能自动恢复。
- 账单：控制台确认套餐、流量用量入口与预算告警都在，静态 IP 没有闲置计费项。

## 日常运维与拆除

- 每月看一次 Lightsail 流量用量与 AWS 账单，接近流量包上限先提醒用户，不要等超额账单出来才说。
- 升级 sing-box 前先备份配置与凭证文件，升级后重跑验收；升级失败就回滚二进制，不要在故障时顺手轮换凭证。
- 节点连不上时按 `references/troubleshooting.md` 的顺序查：实例状态、安全组、服务状态、端口监听、客户端参数、IP 是否被干扰。不要一上来就删机重建。
- 拆除顺序：先删实例，再释放静态 IP，最后查快照与孤儿磁盘。删之前让用户确认客户端配置与凭证已不再需要。

## 来源

- 流程原型：用户提供的飞书文档《自建专属高速节点全链路标准化 SOP（从采购到全端验收）》。
- AWS Lightsail 定价与地域：https://aws.amazon.com/lightsail/pricing 与 https://aws.amazon.com/lightsail/faq/ （2026-12-17 页面，2027-01-01 核对）。
- sing-box 官方仓库与发布：https://github.com/SagerNet/sing-box ，文档 https://sing-box.sagernet.org 。

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.

## Alternatives for better results

- 预算卡死时用 $7 档东京加严格国内直连规则，通常比 $12 档美西更适合日常高频使用；大流量下载多时反过来选美西，超额单价更低。
- 已有 GCP 免费机时先看同目录的 gcp-free-vps-skill，那条线解决的是免费机自身出站，与本 skill 的入站节点是两件事，不要混搭。
