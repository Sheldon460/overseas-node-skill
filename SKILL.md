---
name: overseas-node-skill
description: 把一台纯海外云服务器做成个人专属代理节点（俗称自建机场）的全流程：性价比优先选厂商（Oracle 免费档、RackNerd 年付、Vultr/Linode 东京月付、Contabo 大流量、DMIT 线路优化、AWS Lightsail 稳定档），Ubuntu/Debian + sing-box + VLESS + Reality，SSH 密钥部署，Shadowrocket 与 Clash Verge 双端交付，连通性与账单验收。触发场景：用户说海外服务器做机场、自建节点、买海外服务器搭节点、哪家 VPS 性价比高、sing-box Reality 部署、Shadowrocket/Clash 节点配置、节点连不上或流量账单异常。不用于对外售卖节点或运营公共机场，不用于绕过云厂商服务条款。
---

# 海外服务器自建节点（overseas-node-skill）

把一台海外云服务器做成个人或小团队专属节点：选购 → 安全组 → SSH 免密 → Agent 远程部署 sing-box（VLESS + XTLS Vision + Reality，443 端口）→ 手机/电脑双端交付 → 验收。选厂商**性价比优先**：默认首推 **Vultr 东京 $6/月**（月付灵活、2 TB 流量、支付宝可付），预算极致走年付特价，要大厂稳定走 AWS Lightsail，晚高峰线路走 DMIT。完整梯队与逐家坑在 `references/providers.md`。

版本：v1.1（2027-01-01）。部署脚本在 `scripts/deploy-sing-box.sh`，客户端配置生成在 `scripts/make-client-configs.py`，厂商梯队、AWS 细节、客户端规则、排障分别在 `references/`。

## 红线（先讲清，再开工）

- **用途边界**：只做个人或小团队自用节点。用户要对外售卖、开公共机场、共享给陌生人时，停下说明本 skill 不覆盖，并提醒其自行核对所在地法律法规与云厂商服务条款。不要替用户判断其用途是否合法，给出需要核对的事项即可。
- **账号与付款永远是用户本人的事**：注册云账号、绑卡、身份验证、验证码整段交还用户亲自完成。绝不索要密码、卡号、CVV、验证码，也不要让用户把这些发进聊天。
- **凭证绝不外泄**：节点 UUID、Reality 私钥/公钥、short-id、vless 链接、订阅链接、服务器 IP 与 SSH 私钥，都不写进记忆、普通文件、仓库、日志或公开渠道。服务器上只存 `/etc/sing-box/config.json` 与 `/etc/sing-box/credentials.env`，两者权限 600，目录 700。交付时只给用户本人，并提醒他不要转发。
- **先算账，再建机**：任何付费实例创建前，先报清月费、流量包、超额单价、静态 IP 等附加费，并让用户确认。预算告警只发邮件，不会自动停机，必须明说。
- **破坏性操作先确认**：删实例、删静态 IP、删快照、重装系统、轮换节点凭证（会让旧客户端全部失效）之前，先复述影响，等用户明确确认。
- **价格与规格以官方页面当日为准**：本文价格核对于 2027-01-01 的各厂商官方定价页（第三方数字已在 references 标注），超过 3 个月或用户要下单时，先复核官方页面，不要凭本文数字直接承诺。

## 默认方案（用户不反对就按它走，改编号按改后的走）

- **先问三件事再推荐**：月预算、每月流量、愿不愿意年付。用户没特殊要求时按性价比梯队推：① Vultr 东京 High Performance **$6/月**（1 核 1 GB、2 TB、支付宝可付、按小时删机停计）为默认主力；② 预算极致且接受年付不退款，RackNerd 洛杉矶年付特价 $21.99/年起（或 GreenCloud 东京促销档有货时）；③ 要大厂稳定与账单可预测，AWS Lightsail 东京 $7 档（1 GB/2 TB）或 $12 档（2 GB/3 TB）；④ 晚高峰线路优先，DMIT Eyeball 年付（移动/联通）或 Pro（电信 CN2 GIA）；⑤ Oracle Always Free 能抢到当白赚备用，不作唯一主力。逐家价格、流量口径与坑见 `references/providers.md`，下单前复核官方当日价。
- **地域**：东京优先，延迟通常最低；新加坡、首尔次之；洛杉矶是年付特价与线路优化档的主场，延迟高但便宜或晚高峰稳；大流量备用美西。注意亚太流量减半陷阱（OVH 新加坡配额 500 GB、GreenCloud 亚太减半、AWS 香港减半），比价时按实际可用流量算。
- **不要默认选的**：EC2/GCP/Azure 按量出站（账单失控风险）、DigitalOcean 长期自费（$6 只给 1 TB、无东京，只薅赠金）、Hetzner 新加坡（贵且流量少，欧盟机只作备用）、GreenCloud CN Premium 与搬瓦工 SLA 档（个人过剩）。
- **系统**：Ubuntu 24.04 LTS（或 Debian 12）。不要 Windows：内存占用大且无原生 BBR。架构选 x86_64 或 arm64 均可，部署脚本自动识别。
- **端口**：节点走 TCP 443；SSH 走 TCP 22 且只放行用户当前出口 IP 的 /32，不要把 22 对全网开放。

## 第一阶段：采购与账单护栏

1. 按默认方案梯队与用户确认厂商、地域、套餐、付费周期。确认前报清：月费或年付总额、流量包与口径（入站+出站还是仅出站、亚太是否减半）、超额单价、附加费（地域费/setup fee/备份/快照/静态 IP）、退款与续费口径。年付特价先讲清默认按钱拿不回来做预期。
2. 让用户本人登录厂商控制台，确认登录的是他要付费的那个账号，不要默认浏览器现有会话的身份。注册、绑卡、身份验证、验证码整段交还用户。
3. 账单护栏按厂商类型：AWS 等大厂先设预算告警（明说只发邮件不会自动停机）；Vultr/Linode 等按小时计费确认删机停计、关掉自动备份与快照附加费；预付费小厂确认余额耗尽会停机、提前设续费提醒；年付档记下到期日与续费价。
4. 创建实例：Linux，Ubuntu 24.04 LTS 或 Debian 12，带公网 IPv4。不要选 IPv6-only 套餐，客户端与 Reality 入站都依赖公网 IPv4 可达。不要选带应用预装的镜像，节点机保持干净。
5. SSH 密钥二选一：厂商新建密钥对并下载私钥（提醒只下载一次、权限设 600），或导入用户已有公钥（`cat ~/.ssh/id_ed25519.pub` 的输出）。私钥永远不进聊天、不进仓库。
6. 实例建好后先记四件事再继续：公网 IP、地域、套餐、系统版本。开机先测 IP 连通性：大厂 IP 段被墙/被风控概率高，不行趁按小时计费立刻销毁重开换 IP，不要先部署完才发现连不上。AWS Lightsail 的套餐、地域与创建细节见 `references/aws-lightsail.md`；中国厂商的海外地域只在用户明确指定时才用，并说明这与“纯海外优先”的默认选择不同。

## 第二阶段：安全组与 SSH 免密

1. 在厂商控制台的防火墙/安全组里加规则（Lightsail 在实例 Networking 页，Vultr/Linode 在 Firewall 页；无云防火墙的小厂靠系统内 ufw，部署脚本只在 ufw 已启用时改规则）：TCP 443 来源 0.0.0.0/0；TCP 22 来源只填用户当前出口 IP/32。用户出口 IP 会变时，提醒他 IP 变了要回来改这条规则，不要图省事改成全网放行。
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
- 延迟：客户端测速东京节点通常在 50 到 90ms 量级，洛杉矶/美西节点明显更高；数字只作参考，以用户本地网络实测为准，不要承诺固定延迟。
- 服务端：sing-box 服务 active 且开机自启，443 监听正常，重启实例后节点能自动恢复。
- 账单：控制台确认套餐、流量用量入口与预算告警都在，静态 IP 没有闲置计费项。

## 日常运维与拆除

- 每月看一次厂商控制台的流量用量与账单，接近流量包上限先提醒用户，不要等超额账单出来才说；年付档提前一个月提醒到期与续费价。
- 升级 sing-box 前先备份配置与凭证文件，升级后重跑验收；升级失败就回滚二进制，不要在故障时顺手轮换凭证。
- 节点连不上时按 `references/troubleshooting.md` 的顺序查：实例状态、安全组、服务状态、端口监听、客户端参数、IP 是否被干扰。不要一上来就删机重建。
- 拆除顺序：先删实例，再释放静态 IP，最后查快照与孤儿磁盘。删之前让用户确认客户端配置与凭证已不再需要。

## 来源

- 流程原型：用户提供的飞书文档《自建专属高速节点全链路标准化 SOP（从采购到全端验收）》。
- 各厂商定价与来源清单：`references/providers.md` 末尾（2027-01-01 核对，官方优先，第三方数字已标注）。AWS Lightsail 细节见 `references/aws-lightsail.md`。
- sing-box 官方仓库与发布：https://github.com/SagerNet/sing-box ，文档 https://sing-box.sagernet.org 。

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.

## Alternatives for better results

- 预算卡死时先看年付特价（RackNerd $21.99/年起）加严格国内直连规则；月付里 Vultr 东京 $6/2 TB 通常比 AWS $12 档更划算，AWS 的价值在稳定与账单可预测，不在价格。
- 先用便宜档实测一周晚高峰再决定要不要上线路优化档（DMIT/搬瓦工），不要一上来就付优化税。
- 已有 GCP 免费机时先看同目录的 gcp-free-vps-skill，那条线解决的是免费机自身出站，与本 skill 的入站节点是两件事，不要混搭。
