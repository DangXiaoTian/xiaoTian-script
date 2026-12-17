<div align="center">

# 工藤小天脚本 · xiaoTian Proxy Suite

**sing-box 多协议一键搭建 · 一条订阅 · 全客户端自动识别**

[![AI 代充站](https://img.shields.io/badge/✦%20工藤小天的AI代充站-gongteng.cc-7c3aed?style=for-the-badge)](https://gongteng.cc)

</div>

---

## 🚀 一键安装

```bash
bash <(curl -Ls https://raw.githubusercontent.com/DangXiaoTian/xiaoTian-script/main/xiaotian.sh)
```

国内加速：

```bash
bash <(curl -Ls https://gh-proxy.com/https://raw.githubusercontent.com/DangXiaoTian/xiaoTian-script/main/xiaotian.sh)
```

装完自动输出 **订阅地址 + 二维码**；`xiaotian`（简写 `xt`）随时打开管理菜单。

## ✨ 功能

- sing-box 7 协议节点：VLESS-Reality · Hysteria2 · TUIC · AnyTLS · Trojan · VMess-WS-TLS · Shadowsocks-2022
- 一条订阅，按 UA 自动返回对应格式：mihomo/Clash、旧版 Clash、小火箭/NekoBox、v2rayNG、sing-box 官方
- 菜单里可看单节点链接 / 二维码；网页版订阅中心扫码即用
- 自动开启 BBR、放行防火墙端口、自签证书、全随机凭据、订阅 token 可一键轮换
- 可一键托管 **工藤小天的AI代充站**（静态页或反代本机端口）

## 🎛 菜单

```
xiaotian         管理菜单
xiaotian install 全自动安装（零输入）
xiaotian sub     订阅地址 + 二维码
xiaotian nodes   单节点链接 + 二维码
xiaotian urls    各客户端订阅地址
xiaotian ip      IP 质量 / 流媒体 / AI 解锁检测
xiaotian site    部署工藤小天的AI代充站（gongteng.cc）
```

菜单内：`1` 订阅二维码 · `2` 单节点 · `3` 客户端地址 · `4` 状态 · `5` 管理 · `6` AI 代充站 · `7` IP 检测 · `0` 退出。

## 📱 客户端导入

| 客户端 | 订阅 |
|---|---|
| Clash Verge Rev / mihomo / FlClash / Clash Meta for Android | `<订阅>.yaml` |
| 旧版 Clash for Windows / Clash for Android | `<订阅>-legacy.yaml` |
| Shadowrocket 小火箭 / NekoBox / Hiddify | `<订阅>.txt` |
| v2rayNG / v2rayN / Surfboard | `<订阅>-v2ray.txt` |
| sing-box 官方 | `<订阅>.json` |

直接填 `http://<IP>:8080/sub/<token>` 也会按客户端自动分发，不用记后缀。

## 🛒 工藤小天的AI代充站

```bash
xiaotian site gongteng.cc              # 域名解析到本机后执行（HTTP）
xiaotian site gongteng.cc --tls        # 自动签发 Let's Encrypt
xiaotian site gongteng.cc --tls --proxy 127.0.0.1:3000   # 反代本机站点
```

## 🛠 常用

```bash
xiaotian status          # 状态
xiaotian restart         # 重启核心
xiaotian uninstall       # 卸载
```

需要 root，Ubuntu/Debian/CentOS/Rocky 等，x86_64 / arm64 / armv7。
云服务器请在安全组放行 TCP `8080` 与节点端口（安装会自动放行本机防火墙）。

## 🙏 致谢

- [yonggekkk/sing-box-yg](https://github.com/yonggekkk/sing-box-yg)
- [SagerNet/sing-box](https://github.com/SagerNet/sing-box) · [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo)
- IP 检测：[xykt/IPQuality](https://github.com/xykt/IPQuality) · [ipok.io](https://ipok.io)
