# 海外服务器厂商梯队（性价比优先）

价格核对：2027-01-01，各厂商官方定价页/官方文档优先；标「第三方/未核实」的数字下单前必须以结算页为准。价格变化快，超过 3 个月或真正下单时先复核官方页面，不要凭本文承诺。全部为纯海外厂商；中国厂商的海外地域只在用户明确指定时才用。

选型先问三件事：**月预算多少、每月大概用多少流量、愿不愿意年付锁定期**。再看付款方式（有没有外币信用卡、只能支付宝等）。下面按梯队排，不按品牌名气排。

## 梯队总览

| 梯队 | 选择 | 参考价 | 机房 | 流量 | 适合谁 |
| --- | --- | --- | --- | --- | --- |
| 0 免费 | Oracle Cloud Always Free | $0 | 东京/大阪/新加坡/首尔 | 10 TB 出站 | 愿意折腾注册抢机，能接受回收风险 |
| 1 极致便宜（年付） | RackNerd 年付特价 | $21.99–35.99/年 | 洛杉矶等 | 3–5 TB | 预算优先，接受晚高峰波动、不退款 |
| 1 极致便宜（年付） | GreenCloud 东京 Budget Sale | 约 $25/年（促销，靠库存） | 东京 | 750 GB | 抢到就是赚到，不当长期预期 |
| 2 月付性价比主力 | **Vultr High Performance** | **$6/月** | 东京/新加坡 | **2 TB** | 大多数个人节点，默认首推 |
| 2 月付性价比主力 | Linode Nanode | $5/月 | 东京/大阪/新加坡 | 1 TB，超额 $0.005/GB | 流量可能超、想避开 Vultr IP 段 |
| 2 月付轻量 | UpCloud Starter | €3/月 | 新加坡（无东京） | 0.5 TB | 轻量使用，看重 IP 干净 |
| 2 月付轻量 | OVHcloud VPS-1 | S$5.78/月起 | 新加坡 | 亚太配额 500 GB | 月流量 <500 GB 的轻量节点 |
| 2 月付试错 | HostHatch NVMe 2 GB | $4/月 | 东京/香港/新加坡 | 约 500 GB（第三方） | 先试一个月、亚太备用节点 |
| 3 大流量 | Contabo Cloud VPS 4 | 东京约 $10.85/月（含地域费，第三方） | 东京/新加坡 | 不限量（公平使用） | 大流量下载，能接受长约 |
| 3 大流量/稳定 | AWS Lightsail | $7–12/月 | 东京/新加坡/美西 | 2–3 TB | 要大厂稳定与账单可预测 |
| 3 备用大流量 | Hetzner Cloud 欧盟 | €4.99/月起 | 赫尔辛基等欧盟 | 20 TB | 备用/下载节点，延迟高不作主力 |
| 4 线路优化 | DMIT LAX Eyeball | 约 $88.88/年（第三方） | 洛杉矶 | 1.5 TB | 移动/联通用户，要晚高峰稳定 |
| 4 线路优化 | DMIT LAX Premium (Pro) | $11.90/月 | 洛杉矶 | 1 TB | 电信用户，要 CN2 GIA |
| 4 线路优化 | BandwagonHost CN2 GIA 20G | 约 $169.99/年（第三方，常缺货） | 洛杉矶 DC6/DC9 | 1 TB | 为品牌稳定与免费迁机房付费 |
| 5 只薅赠金 | DigitalOcean | $6/月，新客 $200/60 天 | 新加坡（无东京） | 1 TB | 只做短期测试，长期不划算 |

## 默认推荐顺序（用户没特殊要求时）

1. **先推 Vultr 东京 $6/月**：月付灵活、2 TB 流量、支付宝可付、按小时计费删机停计，开机先测 IP 连通性，不行立刻销毁重开换 IP（成本几美分）。
2. 预算压到极致且接受年付：RackNerd 洛杉矶年付特价（$21.99/年起），先讲清不退款与晚高峰波动。
3. 要大厂稳定、账单省心：AWS Lightsail 东京 $7 档（1 GB/2 TB）或 $12 档（2 GB/3 TB），细节见 `aws-lightsail.md`。
4. 晚高峰线路受不了：DMIT Eyeball 年付（移动/联通）或 Pro（电信 CN2 GIA）。
5. 能抢到 Oracle 免费档就当白赚的备用，不作唯一主力。

## 逐家要点与坑

### Oracle Cloud Always Free（免费档）
- Ampere A1 Flex 免费额度 2026 年 6 月已减半为 2 OCPU / 12 GB（旧教程的 4 OCPU / 24 GB 已作废），10 TB 出站免费，超额亚太约 $0.025/GB。
- 必须绑真实信用卡/借记卡验证，预付卡与虚拟卡不收；home region 注册后不可改，东京/首尔 A1 容量长期紧张要抢机。
- 闲置回收：7 天利用率过低可被回收；免费政策说改就改。结论：能开出来就用，但主力节点另备付费方案。

### RackNerd（极致便宜年付）
- 年付特价：1 GB/3 TB $21.99/年，2 GB/5 TB $35.99/年，洛杉矶标 Asia Optimized，无 CN2 GIA 等优化线路承诺。月付档贵近 10 倍，只买年付特价。
- 支持支付宝、PayPal、信用卡、加密货币。**默认不退款**，年付即锁死一年；IP 段被大量用于代理，被墙/风控概率高，换 IP 收费口径未官方核实。

### GreenCloud（亚太机房多）
- 普通档：Ryzen 亚太（东京/新加坡/香港）$6/月起 750 GB；东京 Budget Sale 约 $25/年是清仓促销，库存靠抢、续费口径未核实。
- CN Premium 东京（CN2 GIA 等三网优化）约 $25/月、500 GB、常缺货、不退款，个人节点不推荐。
- 亚太流量减半，超额加购亚太 $15/TB/月；换 IP $2/次，中国客户 IP 开通 3 小时内被墙可免费换 1 次。支持支付宝/银联。

### Vultr（月付主力首推）
- High Performance 1 核 1 GB NVMe $6/月给 2 TB，超额 $0.01/GB 全球统一；东京、新加坡都有。按小时计费、月封顶，删机停计。
- 支付宝/银联/PayPal/信用卡/加密货币可付；新客赠金最高 $250（条件与有效期下单前看官方 coupons 页）。
- 坑：大厂 IP 段被墙/被前任滥用概率高，开机先测、不行重开；自动备份 +20%、快照另收费，节点机别开。$2.50 纯 IPv6 与 $3.50 仅美东的套餐不要选。

### Linode / Akamai
- Nanode 1 GB $5/月、1 TB，东京双机房加大阪、新加坡；后付费月末出账，超额 $0.005/GB 是主流厂商里最低的。
- 坑：价格断层，2 GB 档明显跳价（下单页为准）；部分新机房可能有区域加价；新账号可能被要求身份审核（经验判断）。

### UpCloud / OVHcloud / HostHatch（轻量档）
- UpCloud Starter €3/月、新加坡、0.5 TB 公平流量、250 Mbit/s 上限，IP 相对干净；预付费、关机也计费，试用转正式至少充 €10。
- OVHcloud VPS-1 新加坡 S$5.78/月起、2 核 4 GB，但亚太流量配额只有 500 GB，超了限速 10 Mbps 基本不可用；「不限量」宣传不含亚太区。订单风控可能要求补证件。
- HostHatch NVMe 2 GB $4/月、东京/香港/新加坡可月付试错；无优化线路承诺，硬盘小、CPU 共享，付款与退款政策未核实。

### Contabo / Hetzner（大流量与备用）
- Contabo Cloud VPS 4 本体 €6.40/月（4 核 8 GB），东京/新加坡另收地域费（第三方约 +$3.1/月，东京实际约 $10.85/月，未官方核实），不限量受公平使用约束，200 Mbps；最低价要 24 个月预付，月付有一次性 setup fee。共享 vCPU 有超售口碑，对节点够用。
- Hetzner 欧盟 €4.99/月起、20 TB、超额 €1/TB，纸面最便宜但到国内延迟高，只作备用；新加坡定价贵且只含 0.5 TB，亚洲主力不要选。按小时计费随删随停，公网 IPv4 另收 €0.50/月，新账号可能被要求证件验证。

### DMIT / BandwagonHost（线路优化档）
- DMIT Eyeball（AS9929/CMIN2）约 $88.88/年、1.5 TB，移动/联通友好；Pro（CN2 GIA）$11.90/月、1 TB。退款与换 IP 规则官网写得很细（开通 6 小时内 IP 被封可免费换等），支持支付宝/微信。子型号价差大，下单看清型号线路。
- BandwagonHost CN2 GIA 入门约 $169.99/年、1 GB/1 TB，常缺货；可免费迁机房换 IP，退款条件相对友好。配置本身不划算，买的是商家长期稳定。
- 线路优化的本质是付「晚高峰保险费」：同配置比 RackNerd 贵约 4 倍。先用便宜档实测晚高峰，受不了再升级，不要一上来就买优化档。

### DigitalOcean / GCP / Azure（不作默认）
- DigitalOcean $6/月只给 1 TB、无东京，长期性价比垫底；价值在新客 $200/60 天赠金做短期测试。
- GCP、Azure 出站流量按量计费且单价高，个人节点容易账单失控；已有免费额度时可用，但单独设预算告警并盯出站量。GCP 免费机自身出站是另一条线，见同目录 gcp-free-vps-skill，不要混搭。

## 通用提醒

- 大厂（Vultr/DO/Linode/AWS）IP 段知名度高，被墙或被风控概率高于小厂；对策是开机先测连通性，靠按小时计费销毁重建换 IP，但频繁换 IP 也可能触发风控。
- 年付特价一律先讲清：退款政策、续费是否同价、商家存续风险。便宜档默认按「钱花出去拿不回来」做预期。
- 任何厂商下单前复核：当日价格、地域库存、流量口径（入站+出站还是仅出站、亚太是否减半）、超额单价、附加费（备份/快照/静态 IP/地域费/setup fee）。
- 账号注册、绑卡、身份验证、验证码永远用户本人完成；预算告警只发邮件不会自动停机（AWS 等大厂），小厂预付余额耗尽会直接停机，提前提醒续费。

## 来源（2027-01-01 核对，官方优先）

- Vultr：https://vultr.com/pricing/compute?region=tokyo ；https://vultr.com/coupons
- Linode：https://akamai.com/cloud/pricing/cpu
- UpCloud：https://upcloud.com/pricing ；https://upcloud.com/fair-transfer-policy
- DigitalOcean：https://digitalocean.com/pricing/droplets
- Hetzner：https://www.hetzner.com/cloud-singapore/
- OVHcloud：https://www.ovhcloud.com/en-sg/vps/vps-singapore/
- Contabo：https://contabo.com/en-us/vps-singapore/
- Oracle：https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm
- RackNerd：https://www.racknerd.com/specials/
- GreenCloud：https://greencloudvps.com/ryzen-kvm-vps.php ；https://greencloudvps.com/budget-kvm-vps.php?location=all
- DMIT：https://www.dmit.io/pages/pricing ；https://docs.dmit.io/zh/guide/instance/refund
- BandwagonHost：https://bandwagonhost.com/cart.php ；https://bandwagonhost.com/terms-of-service.php
- HostHatch：https://hosthatch.com/products
- AWS Lightsail：https://aws.amazon.com/lightsail/pricing
