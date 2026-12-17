<div align="center">

# 工藤小天脚本 · xiaoTian Proxy Suite

**sing-box 多协议一键搭建 · 一条订阅 · 全客户端通用**

[![工藤小天的AI代充站](https://img.shields.io/badge/✦%20工藤小天的AI代充站-gongteng.cc-7c3aed?style=for-the-badge)](https://gongteng.cc)

</div>

## 一键安装

```bash
bash <(curl -Ls https://raw.githubusercontent.com/DangXiaoTian/xiaoTian-script/main/xiaotian.sh)
```

国内加速：

```bash
bash <(curl -Ls https://gh-proxy.com/https://raw.githubusercontent.com/DangXiaoTian/xiaoTian-script/main/xiaotian.sh)
```

装完自动输出 **订阅链接 + 二维码**；输入 `xiaotian`（简写 `xt`）打开管理菜单。

## 功能

- sing-box 7 协议节点：VLESS-Reality · Hysteria2 · TUIC · AnyTLS · Trojan · VMess-WS-TLS · Shadowsocks-2022
- 一条订阅，按 UA 自动返回对应格式：Clash/mihomo、旧版 Clash、小火箭/NekoBox/Hiddify、v2rayNG、sing-box 官方
- 自动开启 BBR、放行防火墙端口、生成自签证书、全随机凭据、token 可一键轮换
- 菜单里可看单节点链接 / 二维码、订阅二维码、各客户端地址、服务状态
- 内置 IP 质量 · 流媒体 · AI 解锁检测（xykt/IPQuality + ipok.io）

## 菜单

```
1 订阅二维码      2 单节点二维码    3 各客户端地址
4 服务状态        5 管理            6 IP 质量检测
0 退出
```

常用命令：`xiaotian status` · `xiaotian sub` · `xiaotian nodes` · `xiaotian urls` · `xiaotian ip` · `xiaotian uninstall`

## 客户端

| 客户端 | 订阅 |
|---|---|
| Clash Verge Rev / mihomo / FlClash / Clash Meta for Android | `<订阅>.yaml` |
| 旧版 Clash for Windows / Clash for Android | `<订阅>-legacy.yaml` |
| Shadowrocket / NekoBox / Hiddify | `<订阅>.txt` |
| v2rayNG / v2rayN | `<订阅>-v2ray.txt` |
| sing-box 官方 | `<订阅>.json` |

直接填 `http://<服务器IP>:<端口>/sub/<token>` 会按客户端自动分发，订阅文件名显示为 `xiaoTian`。
节点名称只显示协议名（Reality / Hysteria2 / TUIC / AnyTLS / Trojan / VMess / SS），不含服务器地址；分组为 `自动选择` + `节点选择`。

## 工藤小天的AI代充站

Claude · ChatGPT · Netflix · 谷歌全家桶 —— [gongteng.cc](https://gongteng.cc)

## 致谢

- [yonggekkk/sing-box-yg](https://github.com/yonggekkk/sing-box-yg)
- [SagerNet/sing-box](https://github.com/SagerNet/sing-box) · [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo)
- IP 检测：[xykt/IPQuality](https://github.com/xykt/IPQuality) · [ipok.io](https://ipok.io)
