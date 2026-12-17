#!/usr/bin/env bash
# ============================================================================
#  工藤小天脚本 · xiaoTian Proxy Suite
#  sing-box 多协议一键搭建 · 一条订阅 · 客户端自动识别
#  VLESS-Reality / Hysteria2 / TUIC v5 / AnyTLS / Trojan / VMess-WS-TLS / SS-2022
#  用法：bash xiaotian.sh            管理菜单
#        bash xiaotian.sh install    全自动安装（零输入）
#        bash xiaotian.sh status|sub|nodes|ip|uninstall
# ============================================================================
XT_HOME="/opt/xt"
XT_ENV="$XT_HOME/xt.env"
XT_GEN="$XT_HOME/gen.py"
XT_CFG="$XT_HOME/sing-box.json"
XT_CERT_DIR="$XT_HOME/cert"
XT_WEB="/var/www/xt"
XT_SUB_DIR="$XT_WEB/sub"
XT_NODES="$XT_HOME/nodes.tsv"
XT_SERVICE="xt-box"
XT_SB="/usr/local/bin/sing-box"
XT_NGINX_CONF="/etc/nginx/conf.d/xt-proxy.conf"
COLOR_MODE="${XIAOTIAN_COLOR:-${XT_COLOR:-auto}}"
STEP=0
STEP_TOTAL=6
SPIN_ON=0
SPIN_LOG=""
C_ON=0
TC=0
GH_MIRROR="${XIAOTIAN_GH_MIRROR:-${XT_GH_MIRROR:-}}"
IPCHECK_URL="https://raw.githubusercontent.com/xykt/IPQuality/main/ip.sh"
IPCHECK_BIN="$XT_HOME/tools/ipquality.sh"

# ---------------------------------------------------------------------------
#  主题
# ---------------------------------------------------------------------------
init_theme() {
  case "$COLOR_MODE" in
    never) C_ON=0 ;;
    always) C_ON=1 ;;
    *) if [ -t 1 ]; then C_ON=1; else C_ON=0; fi ;;
  esac
  if [ -n "${NO_COLOR:-}" ] && [ "$COLOR_MODE" != "always" ]; then C_ON=0; fi
  if [ -t 1 ]; then SPIN_ON=1; fi
  BOLD=""; DIM=""; IT=""; RESET=""; BG_AD=""; BADGE_FG=""
  if [ "$C_ON" = "1" ]; then
    BOLD=$'\e[1m'; DIM=$'\e[2m'; IT=$'\e[3m'; RESET=$'\e[0m'
    if [ "${COLORTERM:-}" = "truecolor" ] || [ "${COLORTERM:-}" = "24bit" ] || [ "$COLOR_MODE" = "always" ]; then
      TC=1
      MINT=$'\e[38;2;94;234;212m'
      CYAN=$'\e[38;2;56;189;248m'
      VIOLET=$'\e[38;2;167;139;250m'
      BLUE=$'\e[38;2;96;165;250m'
      AMBER=$'\e[38;2;252;211;77m'
      ROSE=$'\e[38;2;251;113;133m'
      PINK=$'\e[38;2;244;114;182m'
      SLATE=$'\e[38;2;148;163;184m'
      WHITE=$'\e[38;2;226;232;240m'
      GREEN=$'\e[38;2;52;211;153m'
      RED=$'\e[38;2;248;113;113m'
      BG_AD=$'\e[48;2;124;58;237m'
      BADGE_FG=$'\e[38;2;255;255;255m'
    else
      TC=0
      MINT=$'\e[38;5;79m'; CYAN=$'\e[38;5;39m'; VIOLET=$'\e[38;5;141m'; BLUE=$'\e[38;5;75m'
      AMBER=$'\e[38;5;221m'; ROSE=$'\e[38;5;204m'; PINK=$'\e[38;5;212m'; SLATE=$'\e[38;5;245m'
      WHITE=$'\e[38;5;255m'; GREEN=$'\e[38;5;48m'; RED=$'\e[38;5;203m'
      BG_AD=$'\e[48;5;62m'; BADGE_FG=$'\e[38;5;231m'
    fi
  else
    MINT=""; CYAN=""; VIOLET=""; BLUE=""; AMBER=""; ROSE=""; PINK=""; SLATE=""; WHITE=""; GREEN=""; RED=""
  fi
}

# 渐变色横线：mint -> violet -> amber
grad_rule() {
  local n="${1:-62}" i t t2 r g b
  if [ "$C_ON" != "1" ]; then
    for ((i = 0; i < n; i++)); do printf '─'; done
    return
  fi
  if [ "$TC" != "1" ]; then
    printf '%s' "$VIOLET"; for ((i = 0; i < n; i++)); do printf '─'; done; printf '%s' "$RESET"
    return
  fi
  for ((i = 0; i < n; i++)); do
    t=$((i * 100 / (n - 1)))
    if ((t < 50)); then
      r=$((94 + (167 - 94) * t / 50)); g=$((234 + (139 - 234) * t / 50)); b=$((212 + (250 - 212) * t / 50))
    else
      t2=$((t - 50)); r=$((167 + (252 - 167) * t2 / 50)); g=$((139 + (211 - 139) * t2 / 50)); b=$((250 + (77 - 250) * t2 / 50))
    fi
    printf '\e[38;2;%d;%d;%dm─' "$r" "$g" "$b"
  done
  printf '%s' "$RESET"
}

banner() {
  printf '\n'
  printf '   %s%s%s\n' "$MINT"   "██╗  ██╗██╗ █████╗  ██████╗ ████████╗██╗ █████╗ ███╗   ██╗" "$RESET"
  printf '   %s%s%s\n' "$CYAN"   "╚██╗██╔╝██║██╔══██╗██╔═══██╗╚══██╔══╝██║██╔══██╗████╗  ██║" "$RESET"
  printf '   %s%s%s\n' "$VIOLET" " ╚███╔╝ ██║███████║██║   ██║   ██║   ██║███████║██╔██╗ ██║" "$RESET"
  printf '   %s%s%s\n' "$BLUE"   " ██╔██╗ ██║██╔══██║██║   ██║   ██║   ██║██╔══██║██║╚██╗██║" "$RESET"
  printf '   %s%s%s\n' "$AMBER"  "██╔╝ ██╗██║██║  ██║╚██████╔╝   ██║   ██║██║  ██║██║ ╚████║" "$RESET"
  printf '   %s%s%s\n' "$PINK"   "╚═╝  ╚═╝╚═╝╚═╝  ╚═╝ ╚═════╝    ╚═╝   ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝" "$RESET"
  printf '\n'
  printf '   %s%s工藤小天%s  %s·%s  %sxiaoTian Proxy Suite%s\n' "$BOLD" "$WHITE" "$RESET" "$SLATE" "$RESET" "$SLATE" "$RESET"
  printf '   %s%s%s  %sฅ^•ﻌ•^ฅ%s\n' "$WHITE" "sing-box 多协议 · 一条订阅" "$RESET" "${DIM}${PINK}" "$RESET"
  printf '   %sVLESS-Reality / Hysteria2 / TUIC / AnyTLS%s\n' "$SLATE" "$RESET"
  printf '   %sTrojan / VMess-WS-TLS / Shadowsocks-2022%s\n' "$SLATE" "$RESET"
  if [ "$C_ON" = "1" ]; then
    printf '   %s%s  ✦ 工藤小天的AI代充站 · gongteng.cc ✦  %s\n' "$BG_AD" "$BOLD$BADGE_FG" "$RESET"
  else
    printf '   ✦ 工藤小天的AI代充站 · gongteng.cc ✦\n'
  fi
  printf '\n   %s\n' "$(grad_rule 64)"
}

sect() {
  printf '\n   %s●%s  %s%s%s\n' "$MINT" "$RESET" "$BOLD$WHITE" "$1" "$RESET"
}

row() {
  printf '   %s%-8s%s %s\n' "$SLATE" "$1" "$RESET" "$2"
}

ok() { printf '   %s✔%s  %s\n' "$GREEN" "$RESET" "$1"; }
warn() { printf '   %s▲%s  %s\n' "$AMBER" "$RESET" "$1"; }
bad() { printf '   %s✘%s  %s\n' "$RED" "$RESET" "$1"; }
die() { bad "$1"; exit 1; }

step() {
  STEP=$((STEP + 1))
  printf '\n   %s▸%s %s[%s/%s]%s  %s%s%s\n' "$VIOLET" "$RESET" "$DIM" "$STEP" "$STEP_TOTAL" "$RESET" "$BOLD$WHITE" "$1" "$RESET"
}

card_open() { printf '\n   %s╭─%s %s%s%s\n' "$MINT" "$RESET" "$BOLD$WHITE" "$1" "$RESET"; }
card_line() { printf '   %s│%s %s\n' "$MINT" "$RESET" "$1"; }
card_close() { printf '   %s╰%s%s\n' "$MINT" "$(grad_rule 60)"; }
# 标签按显示宽度补空格（CJK 记 2 列），保证右侧 URL 对齐
pad_lab() { python3 -c 'import sys,unicodedata as u;s=sys.argv[1];w=sum(2 if u.east_asian_width(c) in "WF" else 1 for c in s);sys.stdout.write(s+" "*max(2,28-w))' "$1"; }
labrow() { card_line "${SLATE}$(pad_lab "$1")${RESET}${CYAN}$2${RESET}"; }

spin() {
  local label="$1"; shift
  local log; log=$(mktemp)
  local rc=0
  if [ "$SPIN_ON" = "1" ]; then
    local frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏) i=0 start=$SECONDS pid
    ( "$@" ) >"$log" 2>&1 &
    pid=$!
    while kill -0 "$pid" 2>/dev/null; do
      printf '\r   %s%s%s  %s %s(%ds)%s' "$MINT" "${frames[$((i % 10))]}" "$RESET" "$label" "$DIM" "$((SECONDS - start))" "$RESET"
      i=$((i + 1)); sleep 0.08
    done
    wait "$pid"; rc=$?
    printf '\r%*s\r' 78 ''
  else
    ( "$@" ) >"$log" 2>&1; rc=$?
  fi
  SPIN_LOG="$log"
  if [ "$rc" = "0" ]; then
    printf '   %s✔%s  %s\n' "$GREEN" "$RESET" "$label"
  else
    printf '   %s✘%s  %s\n' "$RED" "$RESET" "$label"
    tail -n 15 "$log" 2>/dev/null | sed 's/^/     /'
  fi
  return "$rc"
}

# ---------------------------------------------------------------------------
#  基础工具
# ---------------------------------------------------------------------------
need_root() { [ "$(id -u)" = "0" ] || die "请用 root 运行：sudo bash $0"; }

detect_pm() {
  if command -v apt-get >/dev/null 2>&1; then PM=apt
  elif command -v dnf >/dev/null 2>&1; then PM=dnf
  elif command -v yum >/dev/null 2>&1; then PM=yum
  else PM=none; fi
}

update_index() {
  case "$PM" in
    apt) DEBIAN_FRONTEND=noninteractive apt-get update -qq ;;
    dnf) dnf makecache -q ;;
    yum) yum makecache -q ;;
    *) return 0 ;;
  esac
}

install_deps() {
  case "$PM" in
    apt) DEBIAN_FRONTEND=noninteractive apt-get install -y -qq curl ca-certificates openssl python3 qrencode nginx >/dev/null ;;
    dnf) dnf install -y -q epel-release >/dev/null 2>&1 || true; dnf install -y -q curl ca-certificates openssl python3 qrencode nginx >/dev/null ;;
    yum) yum install -y -q epel-release >/dev/null 2>&1 || true; yum install -y -q curl ca-certificates openssl python3 qrencode nginx >/dev/null ;;
    *) return 0 ;;
  esac
  command -v systemctl >/dev/null 2>&1 || return 0
  systemctl enable --now nginx >/dev/null 2>&1 || true
}

detect_ip() {
  local ip=""
  local u
  if [ -n "${XIAOTIAN_IP_OVERRIDE:-${XT_IP_OVERRIDE:-}}" ]; then printf '%s' "${XIAOTIAN_IP_OVERRIDE:-$XT_IP_OVERRIDE}"; return; fi
  for u in https://api.ipify.org https://ipv4.icanhazip.com https://ifconfig.me/ip; do
    ip=$(curl -fsS --max-time 8 "$u" 2>/dev/null | tr -d '[:space:]' || true)
    if [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then break; fi
    ip=""
  done
  if [ -z "$ip" ]; then ip=$(hostname -I 2>/dev/null | awk '{print $1}'); fi
  printf '%s' "$ip"
}

port_busy() {
  local p="$1" proto="${2:-tcp}" out=""
  if [ "$proto" = "udp" ]; then
    out=$(ss -lnup 2>/dev/null | awk 'NR>1{print $4}')
  else
    out=$(ss -lntp 2>/dev/null | awk 'NR>1{print $4}')
  fi
  printf '%s\n' "$out" | grep -qE "[:.]${p}\$"
}

pick_port() {
  local p="$1" proto="$2" i
  for ((i = 0; i < 80; i++)); do
    if ! port_busy "$p" "$proto"; then printf '%s' "$p"; return; fi
    p=$((p + 1))
  done
  printf '%s' "$p"
}

load_env() {
  [ -f "$XT_ENV" ] || return 1
  set -a
  # shellcheck disable=SC1090
  . "$XT_ENV"
  set +a
  return 0
}

is_installed() { [ -f "$XT_ENV" ] && [ -f "$XT_CFG" ] && command -v "$XT_SB" >/dev/null 2>&1; }

sub_base() { printf 'http://%s:%s/sub/%s' "$XT_IP" "$XT_SUB_PORT" "$XT_TOKEN"; }

qr_print() {
  if command -v qrencode >/dev/null 2>&1; then
    qrencode -t ANSIUTF8 -m 1 "$1" 2>/dev/null | sed 's/^/   /'
  else
    warn "未安装 qrencode，只显示链接"
  fi
}

clear_screen() {
  if [ -t 1 ]; then printf '\033[2J\033[3J\033[H'; else printf '\n'; fi
}

pause_enter() {
  printf '\n   %s%s%s ' "$SLATE" "${1:-按回车返回主页面}" "$RESET"
  read -r _ || true
  printf '\n'
}

# ---------------------------------------------------------------------------
#  生成器（python）安装到 /opt/xt/gen.py
# ---------------------------------------------------------------------------
write_gen() {
  mkdir -p "$XT_HOME" "$XT_SUB_DIR" "$XT_CERT_DIR" "$XT_WEB"
  cat >"$XT_GEN" <<'PYEOF'
#!/usr/bin/env python3
# 工藤小天脚本 · 配置 / 订阅生成器
import base64, glob, json, os, secrets, subprocess, sys, urllib.parse, uuid

ENV_FILE = "/opt/xt/xt.env"
CFG = "/opt/xt/sing-box.json"
SUB_DIR = "/var/www/xt/sub"
NGINX_CONF = "/etc/nginx/conf.d/xt-proxy.conf"
NODES_TSV = "/opt/xt/nodes.tsv"
CERT = "/opt/xt/cert/xt.crt"
KEY = "/opt/xt/cert/xt.key"
SNI = "www.bing.com"
RSNI = "www.microsoft.com"
PROTOS = ["Reality", "Hysteria2", "TUIC", "AnyTLS", "Trojan", "VMess", "SS"]


def flag_of(cc):
    cc = (cc or "").strip().upper()
    if len(cc) == 2 and cc.isalpha():
        return "".join(chr(0x1F1E6 + ord(ch) - 65) for ch in cc)
    return "\U0001F310"


def country_of(E):
    cc = (E.get("COUNTRY") or "").strip().upper()
    if len(cc) == 2 and cc.isalpha():
        return cc
    ip = (E.get("XT_IP") or "").strip()
    if not ip:
        return ""
    urls = ["https://ipinfo.io/%s/country" % ip,
            "http://ip-api.com/line/%s?fields=countryCode" % ip,
            "https://api.country.is/%s" % ip]
    for url in urls:
        try:
            out = subprocess.run(["curl", "-s", "--max-time", "8", url],
                                 capture_output=True, text=True).stdout.strip()
        except Exception:
            continue
        c = ""
        if out.startswith("{"):
            try:
                c = str(json.loads(out).get("country") or "")
            except Exception:
                c = ""
        elif out:
            c = out.splitlines()[0]
        c = c.strip().upper()
        if len(c) == 2 and c.isalpha():
            E["COUNTRY"] = c
            try:
                write_env(E)
            except Exception:
                pass
            return c
    return ""


def node_names(E):
    # 节点名前缀：国旗 emoji + 国家缩写（如 🇺🇸 US-Reality），不带服务器 IP
    cc = country_of(E)
    return [flag_of(cc) + " " + cc + "-" + p if cc else p for p in PROTOS]


RULES_DIR = "/var/www/xt/rules"
RULE_NAMES = ["private.yaml", "direct.yaml", "cncidr.yaml"]
RULE_SOURCES = {
    "private.yaml": "private.txt",
    "direct.yaml": "direct.txt",
    "cncidr.yaml": "cncidr.txt",
}
RULE_MIRRORS = [
    "https://raw.githubusercontent.com/Loyalsoldier/clash-rules/release/",
    "https://cdn.jsdelivr.net/gh/Loyalsoldier/clash-rules@release/",
    "https://ghproxy.net/https://raw.githubusercontent.com/Loyalsoldier/clash-rules/release/",
    "https://gh-proxy.com/https://raw.githubusercontent.com/Loyalsoldier/clash-rules/release/",
]

# 这些域名必须走代理（放在国内直连之前，避免被 direct 列表抢走）
AI_DOMAINS = [
    "claude.ai", "claude.com", "anthropic.com", "claudeusercontent.com",
    "openai.com", "chatgpt.com", "oaistatic.com", "oaiusercontent.com", "openaiapi.com",
    "auth0.openai.com", "sora.com", "perplexity.ai", "poe.com",
    "gemini.google.com", "aistudio.google.com", "generativelanguage.googleapis.com",
    "makersuite.google.com", "bard.google.com", "deepmind.com", "deepmind.google",
    "notebooklm.google.com", "labs.google", "ai.google.dev",
    "grok.com", "x.ai", "copilot.microsoft.com", "cursor.sh", "cursor.com",
    "midjourney.com", "suno.com", "suno.ai", "elevenlabs.io", "runwayml.com",
    "openrouter.ai", "huggingface.co", "meta.ai", "pi.ai", "character.ai",
    "mistral.ai", "cohere.com", "cerebras.ai", "together.ai", "groq.com",
    "leonardo.ai", "ideogram.ai", "klingai.com", "hailuoai.video", "vidu.com",
]
STREAM_DOMAINS = [
    "netflix.com", "netflix.net", "nflxext.com", "nflximg.com", "nflximg.net",
    "nflxso.net", "nflxvideo.net", "nflxsearch.net", "fast.com",
    "disneyplus.com", "disney-plus.net", "disneystreaming.com", "dssott.com", "bamgrid.com",
    "hulu.com", "hbomax.com", "max.com", "hbo.com", "primevideo.com", "amazonvideo.com",
    "aiv-cdn.net", "aiv-delivery.net", "spotify.com", "scdn.co", "spotifycdn.com",
    "youtube.com", "googlevideo.com", "ytimg.com", "youtu.be", "yt3.ggpht.com",
    "tiktok.com", "tiktokv.com", "tiktokcdn.com", "tiktokcdn-us.com", "musical.ly",
    "twitch.tv", "ttvnw.net", "jtvnw.net", "crunchyroll.com", "viki.com", "viu.com",
    "peacocktv.com", "paramountplus.com", "starplus.com", "hotstar.com",
    "dazn.com", "dazn-api.com", "soundcloud.com", "deezer.com",
]
ADS_DOMAINS = [
    "doubleclick.net", "googlesyndication.com", "googleadservices.com",
    "google-analytics.com", "googletagmanager.com", "adservice.google.com",
    "adnxs.com", "adsrvr.org", "taboola.com", "outbrain.com", "criteo.com", "criteo.net",
    "adcolony.com", "applovin.com", "unityads.unity3d.com", "amplitude.com", "mixpanel.com",
    "adjust.com", "appsflyer.com", "flurry.com", "umeng.com", "cnzz.com", "51.la",
    "pos.baidu.com", "cpro.baidu.com", "eclick.baidu.com", "gdt.qq.com", "e.qq.com",
    "adsmind.gdtimg.com", "tanx.com", "mmstat.com", "log.mmstat.com",
    "beacon.qq.com", "sdk.e.qq.com", "pangolin-sdk-toutiao.com", "ad.oceanengine.com",
]
CN_DIRECT_EMBED = [
    "gov.cn", "gov.hk", "gov.mo", "mil.cn", "81.cn", "icbc.com.cn", "95588.com",
    "ccb.com", "abchina.com", "bankofchina.com", "boc.cn", "bankcomm.com", "cmbchina.com",
    "psbc.com", "spdb.com.cn", "citicbank.com", "cebbank.com", "cmbc.com.cn", "hxb.com.cn",
    "cib.com.cn", "pingan.com", "unionpay.com", "95516.com", "alipay.com", "tenpay.com",
    "sse.com.cn", "szse.cn", "10086.cn", "10010.com", "189.cn", "95598.cn", "12306.cn",
    "edu.cn", "chsi.com.cn", "cnki.net", "cn", "qq.com", "tencent.com", "baidu.com",
    "bdstatic.com", "taobao.com", "tmall.com", "alicdn.com", "aliyun.com", "jd.com",
    "bilibili.com", "hdslb.com", "weibo.com", "zhihu.com", "douyin.com", "meituan.com",
    "pinduoduo.com", "163.com", "mi.com", "huawei.com", "csdn.net", "weixin.qq.com",
    "qpic.cn", "qlogo.cn", "gtimg.cn", "myqcloud.com", "iqiyi.com", "youku.com", "163yun.com",
]


def ensure_rules(force=False):
    """下载国内直连 / 私网 / CN CIDR 规则集到 RULES_DIR（失败保留旧文件）。"""
    os.makedirs(RULES_DIR, exist_ok=True)
    ok = True
    for name in RULE_NAMES:
        dest = os.path.join(RULES_DIR, name)
        if (not force) and os.path.isfile(dest) and os.path.getsize(dest) > 2000:
            continue
        got = False
        tmp = dest + ".tmp"
        src = RULE_SOURCES.get(name, name)
        for mirror in RULE_MIRRORS:
            try:
                r = subprocess.run(
                    ["curl", "-fsSL", "--connect-timeout", "8", "--max-time", "90", "-o", tmp, mirror + src],
                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            except OSError:
                break
            if r.returncode == 0 and os.path.isfile(tmp) and os.path.getsize(tmp) > 2000:
                os.replace(tmp, dest)
                got = True
                break
        try:
            if os.path.isfile(dest + ".tmp"):
                os.remove(dest + ".tmp")
        except OSError:
            pass
        if not got:
            ok = False
    return ok


def load_env(p=ENV_FILE):
    d = {}
    with open(p, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            d[k.strip()] = v.strip()
    return d


def write_env(d, p=ENV_FILE):
    order = ["XT_IP", "COUNTRY", "XT_TOKEN", "XT_SUB_PORT", "P_VLESS", "P_HY2", "P_TUIC", "P_ANYTLS",
             "P_TROJAN", "P_VMESS", "P_SS", "UUID", "UUID_VMESS", "UUID_TUIC", "PASS_HY2",
             "OBFS_HY2", "PASS_TUIC", "PASS_ANYTLS", "PASS_TROJAN", "PASS_SS", "SHORT_ID",
             "WS_PATH", "REALITY_PRIV", "REALITY_PUB", "CORE_TAG"]
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write("# 工藤小天脚本 · 凭据与端口（勿泄露）\n")
        for k in order:
            if k in d:
                f.write("%s=%s\n" % (k, d[k]))
        for k in d:
            if k not in order:
                f.write("%s=%s\n" % (k, d[k]))
    try:
        os.chmod(p, 0o600)
    except OSError:
        pass


def cmd_init_env(a):
    path, ip = a[0], a[1]
    force = "--force" in a
    if os.path.exists(path) and not force:
        return
    e = {
        "XT_IP": ip,
        "XT_TOKEN": secrets.token_hex(12),
        "XT_SUB_PORT": os.environ.get("P_SUB", "8080"),
        "P_VLESS": os.environ.get("P_VLESS", "443"),
        "P_HY2": os.environ.get("P_HY2", "443"),
        "P_TUIC": os.environ.get("P_TUIC", "8443"),
        "P_ANYTLS": os.environ.get("P_ANYTLS", "8444"),
        "P_TROJAN": os.environ.get("P_TROJAN", "8445"),
        "P_VMESS": os.environ.get("P_VMESS", "8446"),
        "P_SS": os.environ.get("P_SS", "8388"),
        "UUID": str(uuid.uuid4()),
        "UUID_VMESS": str(uuid.uuid4()),
        "UUID_TUIC": str(uuid.uuid4()),
        "PASS_HY2": secrets.token_hex(16),
        "OBFS_HY2": secrets.token_hex(8),
        "PASS_TUIC": secrets.token_hex(16),
        "PASS_ANYTLS": secrets.token_hex(16),
        "PASS_TROJAN": secrets.token_hex(16),
        "PASS_SS": base64.b64encode(os.urandom(16)).decode(),
        "SHORT_ID": os.environ.get("SHORT_ID") or secrets.token_hex(4),
        "WS_PATH": "/" + secrets.token_hex(4),
        "REALITY_PRIV": os.environ.get("REALITY_PRIV", ""),
        "REALITY_PUB": os.environ.get("REALITY_PUB", ""),
        "CORE_TAG": os.environ.get("CORE_TAG", "v1.14.9"),
    }
    write_env(e, path)
    os.makedirs(SUB_DIR, exist_ok=True)


def cmd_retoken(_a):
    e = load_env()
    e["XT_TOKEN"] = secrets.token_hex(12)
    write_env(e)
    all_none(e)


# ---------------------------------------------------------------------------
#  sing-box 服务端配置
# ---------------------------------------------------------------------------
def build_config(E):
    def tls(alpn):
        return {"enabled": True, "server_name": SNI, "alpn": alpn,
                "certificate_path": CERT, "key_path": KEY}

    def P(k):
        return int(E[k])

    inb = []
    inb.append({"type": "vless", "tag": "vless-reality", "listen": "::", "listen_port": P("P_VLESS"),
                "users": [{"name": "xt", "uuid": E["UUID"], "flow": "xtls-rprx-vision"}],
                "tls": {"enabled": True, "server_name": RSNI,
                        "reality": {"enabled": True,
                                    "handshake": {"server": RSNI, "server_port": 443},
                                    "private_key": E["REALITY_PRIV"],
                                    "short_id": [E["SHORT_ID"]]}}})
    inb.append({"type": "hysteria2", "tag": "hysteria2", "listen": "::", "listen_port": P("P_HY2"),
                "users": [{"name": "xt", "password": E["PASS_HY2"]}],
                "obfs": {"type": "salamander", "password": E["OBFS_HY2"]},
                "masquerade": "https://www.bing.com",
                "tls": tls(["h3"])})
    inb.append({"type": "tuic", "tag": "tuic", "listen": "::", "listen_port": P("P_TUIC"),
                "users": [{"name": "xt", "uuid": E["UUID_TUIC"], "password": E["PASS_TUIC"]}],
                "congestion_control": "bbr",
                "tls": tls(["h3"])})
    inb.append({"type": "anytls", "tag": "anytls", "listen": "::", "listen_port": P("P_ANYTLS"),
                "users": [{"name": "xt", "password": E["PASS_ANYTLS"]}],
                "tls": tls(["h2", "http/1.1"])})
    inb.append({"type": "trojan", "tag": "trojan", "listen": "::", "listen_port": P("P_TROJAN"),
                "users": [{"name": "xt", "password": E["PASS_TROJAN"]}],
                "tls": tls(["h2", "http/1.1"])})
    inb.append({"type": "vmess", "tag": "vmess-ws", "listen": "::", "listen_port": P("P_VMESS"),
                "users": [{"name": "xt", "uuid": E["UUID_VMESS"], "alterId": 0}],
                "transport": {"type": "ws", "path": E["WS_PATH"]},
                "tls": tls(["h2", "http/1.1"])})
    inb.append({"type": "shadowsocks", "tag": "ss", "listen": "::", "listen_port": P("P_SS"),
                "method": "2022-blake3-aes-128-gcm", "password": E["PASS_SS"]})
    return {"log": {"level": "warn", "timestamp": True},
            "inbounds": inb,
            "outbounds": [{"type": "direct", "tag": "direct"}],
            "route": {"final": "direct"}}


def cmd_config(_a):
    E = load_env()
    c = build_config(E)
    os.makedirs(os.path.dirname(CFG), exist_ok=True)
    with open(CFG, "w", encoding="utf-8") as f:
        json.dump(c, f, indent=2, ensure_ascii=False)
        f.write("\n")


# ---------------------------------------------------------------------------
#  节点链接（URI）
# ---------------------------------------------------------------------------
def b64url(s):
    if isinstance(s, str):
        s = s.encode()
    return base64.urlsafe_b64encode(s).decode().rstrip("=")


def q(s):
    return urllib.parse.quote(str(s), safe="")


def node_uris(E):
    ip = E["XT_IP"]
    nm = node_names(E)
    qn = [urllib.parse.quote(n) for n in nm]
    out = []
    out.append((nm[0],
                "vless://%s@%s:%s?encryption=none&flow=xtls-rprx-vision&security=reality&sni=%s"
                "&fp=chrome&pbk=%s&sid=%s&type=tcp&headerType=none#%s"
                % (E["UUID"], ip, E["P_VLESS"], RSNI, E["REALITY_PUB"], E["SHORT_ID"], qn[0])))
    out.append((nm[1],
                "hysteria2://%s@%s:%s/?sni=%s&insecure=1&obfs=salamander&obfs-password=%s#%s"
                % (q(E["PASS_HY2"]), ip, E["P_HY2"], SNI, q(E["OBFS_HY2"]), qn[1])))
    out.append((nm[2],
                "tuic://%s:%s@%s:%s?congestion_control=bbr&udp_relay_mode=native&alpn=h3&sni=%s"
                "&allow_insecure=1&insecure=1#%s"
                % (E["UUID_TUIC"], q(E["PASS_TUIC"]), ip, E["P_TUIC"], SNI, qn[2])))
    out.append((nm[3],
                "anytls://%s@%s:%s?security=tls&sni=%s&insecure=1&fp=chrome#%s"
                % (q(E["PASS_ANYTLS"]), ip, E["P_ANYTLS"], SNI, qn[3])))
    out.append((nm[4],
                "trojan://%s@%s:%s?security=tls&sni=%s&type=tcp&allowInsecure=1&fp=chrome#%s"
                % (q(E["PASS_TROJAN"]), ip, E["P_TROJAN"], SNI, qn[4])))
    vm = {"v": "2", "ps": nm[5], "add": ip, "port": str(E["P_VMESS"]), "id": E["UUID_VMESS"],
          "aid": "0", "scy": "auto", "net": "ws", "type": "none", "host": SNI,
          "path": E["WS_PATH"], "tls": "tls", "sni": SNI, "alpn": "", "fp": ""}
    out.append((nm[5], "vmess://" + base64.b64encode(
        json.dumps(vm, separators=(",", ":")).encode()).decode()))
    out.append((nm[6],
                "ss://%s@%s:%s#%s" % (b64url("2022-blake3-aes-128-gcm:" + E["PASS_SS"]),
                                       ip, E["P_SS"], qn[6])))
    return out


# ---------------------------------------------------------------------------
#  mihomo / Clash 订阅
# ---------------------------------------------------------------------------
def yaml_nodes(E, names):
    ip = E["XT_IP"]
    parts = []
    parts.append("""  - name: "%s"
    type: vless
    server: %s
    port: %s
    uuid: %s
    network: tcp
    udp: true
    tls: true
    flow: xtls-rprx-vision
    servername: %s
    client-fingerprint: chrome
    reality-opts:
      public-key: %s
      short-id: "%s"
""" % (names[0], ip, E["P_VLESS"], E["UUID"], RSNI, E["REALITY_PUB"], E["SHORT_ID"]))
    parts.append("""  - name: "%s"
    type: hysteria2
    server: %s
    port: %s
    password: "%s"
    obfs: salamander
    obfs-password: "%s"
    sni: %s
    skip-cert-verify: true
    up: "80 Mbps"
    down: "400 Mbps"
""" % (names[1], ip, E["P_HY2"], E["PASS_HY2"], E["OBFS_HY2"], SNI))
    parts.append("""  - name: "%s"
    type: tuic
    server: %s
    port: %s
    uuid: %s
    password: "%s"
    sni: %s
    alpn: [h3]
    skip-cert-verify: true
    congestion-controller: bbr
    udp-relay-mode: native
    disable-sni: false
""" % (names[2], ip, E["P_TUIC"], E["UUID_TUIC"], E["PASS_TUIC"], SNI))
    parts.append("""  - name: "%s"
    type: anytls
    server: %s
    port: %s
    password: "%s"
    sni: %s
    skip-cert-verify: true
    client-fingerprint: chrome
    udp: true
""" % (names[3], ip, E["P_ANYTLS"], E["PASS_ANYTLS"], SNI))
    parts.append("""  - name: "%s"
    type: trojan
    server: %s
    port: %s
    password: "%s"
    sni: %s
    skip-cert-verify: true
    udp: true
""" % (names[4], ip, E["P_TROJAN"], E["PASS_TROJAN"], SNI))
    parts.append("""  - name: "%s"
    type: vmess
    server: %s
    port: %s
    uuid: %s
    alterId: 0
    cipher: auto
    tls: true
    servername: %s
    skip-cert-verify: true
    network: ws
    udp: true
    ws-opts:
      path: %s
      headers:
        Host: %s
""" % (names[5], ip, E["P_VMESS"], E["UUID_VMESS"], SNI, E["WS_PATH"], SNI))
    parts.append("""  - name: "%s"
    type: ss
    server: %s
    port: %s
    cipher: 2022-blake3-aes-128-gcm
    password: "%s"
    udp: true
""" % (names[6], ip, E["P_SS"], E["PASS_SS"]))
    return parts


def _rule_lines(domains, target, indent="  - "):
    return ["%sDOMAIN-SUFFIX,%s,%s" % (indent, d, target) for d in domains]


def build_yaml(E, sel_names, legacy=False):
    ip = E["XT_IP"]
    port = E["XT_SUB_PORT"]
    use_rules = (not legacy) and all(os.path.isfile(os.path.join(RULES_DIR, n)) for n in RULE_NAMES)
    names = list(sel_names)
    out = []
    out.append("# 工藤小天脚本 · xiaoTian Proxy Suite · mihomo / Clash 订阅")
    out.append("# 由 xiaotian 自动生成，请勿手工修改")
    out.append("mixed-port: 7890")
    out.append("allow-lan: false")
    out.append("mode: rule")
    out.append("log-level: info")
    out.append("ipv6: false")
    if not legacy:
        out.append("unified-delay: true")
        out.append("tcp-concurrent: true")
        out.append("profile:")
        out.append("  store-selected: true")
        out.append("  store-fake-ip: true")
        out.append("")
        out.append("sniffer:")
        out.append("  enable: true")
        out.append("  force-dns-mapping: true")
        out.append("  parse-pure-ip: true")
        out.append("  override-destination: false")
        out.append("  sniff:")
        out.append("    TLS:")
        out.append("      ports: [443, 8443]")
        out.append("    HTTP:")
        out.append("      ports: [80, 8080-8880]")
        out.append("      override-destination: true")
        out.append("    QUIC:")
        out.append("      ports: [443, 8443]")
        out.append("")
        out.append("dns:")
        out.append("  enable: true")
        out.append("  ipv6: false")
        out.append("  enhanced-mode: fake-ip")
        out.append("  fake-ip-range: 198.18.0.1/16")
        out.append("  fake-ip-filter:")
        out.append('    - "*.lan"')
        out.append('    - "*.local"')
        out.append('    - "localhost.ptlogin2.qq.com"')
        out.append('    - "+.msftconnecttest.com"')
        out.append('    - "+.msftncsi.com"')
        out.append("  default-nameserver:")
        out.append("    - 223.5.5.5")
        out.append("    - 119.29.29.29")
        out.append("  nameserver:")
        out.append("    - https://dns.alidns.com/dns-query")
        out.append("    - https://doh.pub/dns-query")
        out.append("    - 223.5.5.5")
        out.append("    - 119.29.29.29")
        out.append("  fallback:")
        out.append("    - https://1.1.1.1/dns-query")
        out.append("    - https://8.8.8.8/dns-query")
        out.append("    - tls://8.8.4.4")
        out.append("  fallback-filter:")
        out.append("    geoip: true")
        out.append("    geoip-code: CN")
        out.append("    ipcidr:")
        out.append("      - 240.0.0.0/4")
        out.append("      - 127.0.0.1/32")
        out.append("  proxy-server-nameserver:")
        out.append("    - https://223.5.5.5/dns-query")
        out.append("    - 223.5.5.5")
        out.append("")
    out.append("proxies:")
    all_names = node_names(E)
    all_parts = yaml_nodes(E, all_names)
    for n, p in zip(all_names, all_parts):
        if n in names:
            out.append(p.rstrip("\n"))
    out.append("")
    out.append("proxy-groups:")
    out.append('  - name: "自动选择"')
    out.append("    type: url-test")
    out.append('    url: "https://www.gstatic.com/generate_204"')
    out.append("    interval: 300")
    out.append("    tolerance: 50")
    out.append("    proxies:")
    for n in names:
        out.append('      - "%s"' % n)
    out.append('  - name: "节点选择"')
    out.append("    type: select")
    out.append("    proxies:")
    out.append('      - "自动选择"')
    for n in names:
        out.append('      - "%s"' % n)
    out.append("      - DIRECT")
    out.append("")
    if use_rules:
        out.append("rule-providers:")
        out.append("  private:")
        out.append("    type: http")
        out.append("    behavior: domain")
        out.append("    format: yaml")
        out.append('    url: "http://%s:%s/rules/private.yaml"' % (ip, port))
        out.append("    path: ./xt-private.yaml")
        out.append("    interval: 86400")
        out.append("  direct:")
        out.append("    type: http")
        out.append("    behavior: domain")
        out.append("    format: yaml")
        out.append('    url: "http://%s:%s/rules/direct.yaml"' % (ip, port))
        out.append("    path: ./xt-direct.yaml")
        out.append("    interval: 86400")
        out.append("  cncidr:")
        out.append("    type: http")
        out.append("    behavior: ipcidr")
        out.append("    format: yaml")
        out.append('    url: "http://%s:%s/rules/cncidr.yaml"' % (ip, port))
        out.append("    path: ./xt-cncidr.yaml")
        out.append("    interval: 86400")
        out.append("")
    out.append("rules:")
    out += _rule_lines(AI_DOMAINS, "节点选择")
    out += _rule_lines(STREAM_DOMAINS, "节点选择")
    out += _rule_lines(ADS_DOMAINS, "REJECT")
    out.append("  - DOMAIN-SUFFIX,local,DIRECT")
    out.append("  - DOMAIN-SUFFIX,lan,DIRECT")
    if use_rules:
        out.append("  - RULE-SET,private,DIRECT")
    for cidr in ("127.0.0.0/8", "10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16",
                 "169.254.0.0/16", "100.64.0.0/10"):
        out.append("  - IP-CIDR,%s,DIRECT,no-resolve" % cidr)
    out.append("  - IP-CIDR6,::1/128,DIRECT,no-resolve")
    out.append("  - IP-CIDR6,fc00::/7,DIRECT,no-resolve")
    out.append("  - IP-CIDR6,fe80::/10,DIRECT,no-resolve")
    out.append("  - IP-CIDR,%s/32,DIRECT,no-resolve" % ip)
    if use_rules:
        out.append("  - RULE-SET,direct,DIRECT")
        out.append("  - RULE-SET,cncidr,DIRECT,no-resolve")
    else:
        out += _rule_lines(CN_DIRECT_EMBED, "DIRECT")
    out.append("  - GEOIP,CN,DIRECT,no-resolve")
    out.append("  - MATCH,节点选择")
    out.append("")
    return "\n".join(out)


def build_txt(E, basic=False):
    # basic=True：只保留 Xray / v2rayNG / 旧客户端认得的协议（VLESS-Reality / VMess / Trojan / SS）
    keep = ("-Reality", "-VMess", "-Trojan", "-SS")
    lines = [u for n, u in node_uris(E) if (not basic or n.endswith(keep))]
    return base64.b64encode(("\n".join(lines) + "\n").encode()).decode() + "\n"


def sb_node(E, name):
    ip = E["XT_IP"]
    if name.endswith("-Reality"):
        return {"type": "vless", "tag": name, "server": ip, "server_port": int(E["P_VLESS"]),
                "uuid": E["UUID"], "flow": "xtls-rprx-vision",
                "tls": {"enabled": True, "server_name": RSNI,
                        "utls": {"enabled": True, "fingerprint": "chrome"},
                        "reality": {"enabled": True, "public_key": E["REALITY_PUB"],
                                    "short_id": E["SHORT_ID"]}}}
    if name.endswith("-Hysteria2"):
        return {"type": "hysteria2", "tag": name, "server": ip, "server_port": int(E["P_HY2"]),
                "password": E["PASS_HY2"], "obfs": {"type": "salamander", "password": E["OBFS_HY2"]},
                "tls": {"enabled": True, "server_name": SNI, "insecure": True, "alpn": ["h3"]}}
    if name.endswith("-TUIC"):
        return {"type": "tuic", "tag": name, "server": ip, "server_port": int(E["P_TUIC"]),
                "uuid": E["UUID_TUIC"], "password": E["PASS_TUIC"],
                "congestion_control": "bbr", "udp_relay_mode": "native",
                "tls": {"enabled": True, "server_name": SNI, "insecure": True, "alpn": ["h3"]}}
    if name.endswith("-AnyTLS"):
        return {"type": "anytls", "tag": name, "server": ip, "server_port": int(E["P_ANYTLS"]),
                "password": E["PASS_ANYTLS"],
                "tls": {"enabled": True, "server_name": SNI, "insecure": True,
                        "utls": {"enabled": True, "fingerprint": "chrome"}}}
    if name.endswith("-Trojan"):
        return {"type": "trojan", "tag": name, "server": ip, "server_port": int(E["P_TROJAN"]),
                "password": E["PASS_TROJAN"],
                "tls": {"enabled": True, "server_name": SNI, "insecure": True,
                        "utls": {"enabled": True, "fingerprint": "chrome"}}}
    if name.endswith("-VMess"):
        return {"type": "vmess", "tag": name, "server": ip, "server_port": int(E["P_VMESS"]),
                "uuid": E["UUID_VMESS"], "security": "auto", "alter_id": 0,
                "transport": {"type": "ws", "path": E["WS_PATH"], "headers": {"Host": SNI}},
                "tls": {"enabled": True, "server_name": SNI, "insecure": True}}
    if name.endswith("-SS"):
        return {"type": "shadowsocks", "tag": name, "server": ip, "server_port": int(E["P_SS"]),
                "method": "2022-blake3-aes-128-gcm", "password": E["PASS_SS"]}
    raise KeyError(name)


def build_sbjson(E):
    nm = node_names(E)
    nodes = [sb_node(E, n) for n in nm]
    return {"log": {"level": "info"},
            "inbounds": [{"type": "mixed", "tag": "mixed-in", "listen": "127.0.0.1", "listen_port": 2080}],
            "outbounds": [{"type": "selector", "tag": "proxy", "outbounds": ["auto"] + nm,
                           "default": nm[0]},
                          {"type": "urltest", "tag": "auto", "outbounds": nm,
                           "url": "https://www.gstatic.com/generate_204", "interval": "3m"}]
            + nodes + [{"type": "direct", "tag": "direct"}],
            "route": {"final": "proxy", "auto_detect_interface": True}}


# ---------------------------------------------------------------------------
#  写文件
# ---------------------------------------------------------------------------
def w(path, content, mode=0o644):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)
    try:
        os.chmod(path, mode)
    except OSError:
        pass


def write_nginx(E):
    tok = E["XT_TOKEN"]
    port = E["XT_SUB_PORT"]
    ip = E["XT_IP"]
    conf = """# 工藤小天脚本 · 订阅分发（mtime: %s）
map $http_user_agent $xt_ua_file {
    default "%s.yaml";
    ~*clash\\s*for\\s*windows|clash\\s*for\\s*android|clash\\.?premium|clashpremium "%s-legacy.yaml";
    ~*v2rayng|v2rayn|surfboard|quantumult "%s-v2ray.txt";
    ~*sing-box|singbox "%s.json";
    ~*shadowrocket|nekobox|nekoray|hiddify|karing "%s.txt";
    ~*clash|mihomo|stash|flclash|clashmi|nyanpasu "%s.yaml";
}
server {
    listen %s;
    listen [::]:%s;
    server_name _;
    access_log off;
    location = /sub/%s {
        add_header Cache-Control "no-store" always;
        add_header Content-Disposition 'attachment; filename="%s"' always;
        add_header profile-update-interval "24" always;
        rewrite ^ /sub/$xt_ua_file last;
    }
    location /sub/ {
        alias /var/www/xt/sub/;
        autoindex off;
        default_type text/plain;
        add_header Cache-Control "no-store" always;
        add_header Content-Disposition 'attachment; filename="%s"' always;
        add_header profile-update-interval "24" always;
    }
    location /rules/ {
        alias /var/www/xt/rules/;
        autoindex off;
        default_type text/yaml;
        add_header Cache-Control "public, max-age=3600";
    }
    location = / {
        default_type text/plain;
        return 200 "xiaoTian Proxy Suite\\n";
    }
}
""" % (tok, tok, tok, tok, tok, tok, tok, port, port, tok, ip, ip)
    w(NGINX_CONF, conf)


def make_qr_png(path, text):
    try:
        subprocess.run(["qrencode", "-s", "5", "-m", "2", "-o", path, text],
                       check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except OSError:
        pass


def cmd_subs(_a):
    E = load_env()
    ensure_rules()
    tok = E["XT_TOKEN"]
    nodes = node_uris(E)
    nm = node_names(E)
    legacy = [nm[4], nm[5]]
    w(os.path.join(SUB_DIR, tok + ".yaml"), build_yaml(E, nm))
    w(os.path.join(SUB_DIR, tok + "-legacy.yaml"), build_yaml(E, legacy, legacy=True))
    w(os.path.join(SUB_DIR, tok + ".txt"), build_txt(E))
    w(os.path.join(SUB_DIR, tok + "-v2ray.txt"), build_txt(E, basic=True))
    w(os.path.join(SUB_DIR, tok + ".json"), json.dumps(build_sbjson(E), indent=2, ensure_ascii=False) + "\n")
    w(NODES_TSV, "".join("%s\t%s\n" % (n, u) for n, u in nodes), 0o600)
    # 清理不属于当前 token 的旧文件（旧 token / 旧二维码），避免旧订阅仍可访问
    for _f in os.listdir(SUB_DIR):
        if not _f.startswith(tok):
            try:
                os.remove(os.path.join(SUB_DIR, _f))
            except OSError:
                pass
    for i, (_, uri) in enumerate(nodes):
        make_qr_png(os.path.join(SUB_DIR, "%s-qr-%d.png" % (tok, i)), uri)
    base = "http://%s:%s/sub" % (E["XT_IP"], E["XT_SUB_PORT"])
    w(os.path.join(SUB_DIR, tok + ".urls.txt"),
      "一条订阅 %s/%s\n" % (base, tok)
      + "Clash/mihomo %s/%s.yaml\n" % (base, tok)
      + "Clash旧内核 %s/%s-legacy.yaml\n" % (base, tok)
      + "小火箭/NekoBox/Hiddify %s/%s.txt\n" % (base, tok)
      + "v2rayNG/v2rayN %s/%s-v2ray.txt\n" % (base, tok)
      + "sing-box %s/%s.json\n" % (base, tok))
    write_nginx(E)


def all_none(E):
    cmd_config([])
    cmd_subs([])


def cmd_all(_a):
    all_none(load_env())


def cmd_nodes(_a):
    E = load_env()
    for n, u in node_uris(E):
        print("%s\t%s" % (n, u))


def cmd_urls(_a):
    E = load_env()
    base = "http://%s:%s/sub" % (E["XT_IP"], E["XT_SUB_PORT"])
    tok = E["XT_TOKEN"]
    print("all %s/%s" % (base, tok))
    print("meta %s/%s.yaml" % (base, tok))
    print("legacy %s/%s-legacy.yaml" % (base, tok))
    print("text %s/%s.txt" % (base, tok))
    print("v2ray %s/%s-v2ray.txt" % (base, tok))
    print("singbox %s/%s.json" % (base, tok))


def cmd_localtest(_a):
    E = load_env()
    c = build_config(E)
    print(json.dumps(c))


def main():
    if len(sys.argv) < 2:
        print("usage: gen.py init-env|config|subs|all|retoken|nodes|urls")
        return 1
    cmd = sys.argv[1]
    arg = sys.argv[2:]
    if cmd == "init-env":
        cmd_init_env(arg)
    elif cmd == "config":
        cmd_config(arg)
    elif cmd == "subs":
        cmd_subs(arg)
    elif cmd == "all":
        cmd_all(arg)
    elif cmd == "retoken":
        cmd_retoken(arg)
    elif cmd == "nodes":
        cmd_nodes(arg)
    elif cmd == "urls":
        cmd_urls(arg)
    elif cmd == "localtest":
        cmd_localtest(arg)
    else:
        print("unknown command", cmd)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
PYEOF
  chmod 755 "$XT_GEN"
}

# ---------------------------------------------------------------------------
#  安装步骤
# ---------------------------------------------------------------------------
install_core() {
  local tag="${CORE_TAG:-}" ver name url tmp bin
  if [ -z "$tag" ]; then
    tag=$(curl -fsSL --max-time 15 https://api.github.com/repos/SagerNet/sing-box/releases/latest 2>/dev/null \
      | python3 -c 'import sys,json;print(json.load(sys.stdin)["tag_name"])' 2>/dev/null || true)
  fi
  [ -n "$tag" ] || tag="v1.14.9"
  ver=${tag#v}
  name="sing-box-${ver}-linux-${SB_ARCH}.tar.gz"
  url="https://github.com/SagerNet/sing-box/releases/download/${tag}/${name}"
  if [ -n "$GH_MIRROR" ]; then url="${GH_MIRROR%/}/${url}"; fi
  tmp=$(mktemp -d)
  if ! curl -fsSL --retry 2 --connect-timeout 20 -o "$tmp/sb.tgz" "$url"; then
    rm -rf "$tmp"
    return 1
  fi
  tar xzf "$tmp/sb.tgz" -C "$tmp"
  bin=$(find "$tmp" -maxdepth 2 -type f -name sing-box | head -n 1)
  if [ -z "$bin" ]; then rm -rf "$tmp"; return 1; fi
  install -m 755 "$bin" "$XT_SB"
  rm -rf "$tmp"
  printf '%s\n' "$tag" > "$XT_HOME/core.tag"
  CORE_TAG="$tag"
}

gen_cert() {
  mkdir -p "$XT_CERT_DIR"
  if [ ! -f "$XT_CERT_DIR/xt.crt" ] || [ ! -f "$XT_CERT_DIR/xt.key" ]; then
    openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes \
      -keyout "$XT_CERT_DIR/xt.key" -out "$XT_CERT_DIR/xt.crt" -days 3650 \
      -subj "/CN=www.bing.com" -addext "subjectAltName=DNS:www.bing.com,DNS:bing.com" >/dev/null 2>&1
    chmod 600 "$XT_CERT_DIR/xt.key"
    chmod 644 "$XT_CERT_DIR/xt.crt"
  fi
}

write_unit() {
  cat >"/etc/systemd/system/${XT_SERVICE}.service" <<EOF
[Unit]
Description=xiaoTian Proxy Suite core (sing-box)
After=network-online.target nss-lookup.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=${XT_SB} run -c ${XT_CFG}
Restart=on-failure
RestartSec=2
LimitNOFILE=1048576
NoNewPrivileges=true
ProtectSystem=full
ProtectHome=true
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload
}

bbR() {
  cat >/etc/sysctl.d/99-xt.conf <<'EOF'
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
net.core.somaxconn=8192
net.ipv4.tcp_fastopen=3
EOF
  sysctl --system >/dev/null 2>&1 || true
}

gen_env_step() {
  local ip keypair priv pub sid
  ip=$(detect_ip)
  if [ -z "$ip" ]; then ip="127.0.0.1"; fi
  if [ ! -f "$XT_ENV" ]; then
    keypair=$("$XT_SB" generate reality-keypair 2>/dev/null)
    priv=$(printf '%s\n' "$keypair" | awk -F': ' '/PrivateKey/{print $2}')
    pub=$(printf '%s\n' "$keypair" | awk -F': ' '/PublicKey/{print $2}')
    sid=$(openssl rand -hex 4)
    P_SUB=$(pick_port 8080 tcp)
    P_VLESS=$(pick_port 443 tcp)
    P_HY2=$(pick_port 443 udp)
    P_TUIC=$(pick_port 8443 udp)
    P_ANYTLS=$(pick_port 8444 tcp)
    P_TROJAN=$(pick_port 8445 tcp)
    P_VMESS=$(pick_port 8446 tcp)
    P_SS=$(pick_port 8388 tcp)
    REALITY_PRIV="$priv" REALITY_PUB="$pub" SHORT_ID="$sid" CORE_TAG="$CORE_TAG" \
      P_SUB="$P_SUB" P_VLESS="$P_VLESS" P_HY2="$P_HY2" P_TUIC="$P_TUIC" \
      P_ANYTLS="$P_ANYTLS" P_TROJAN="$P_TROJAN" P_VMESS="$P_VMESS" P_SS="$P_SS" \
      python3 "$XT_GEN" init-env "$XT_ENV" "$ip" --force
  fi
  load_env
  if [ -z "${REALITY_PRIV:-}" ] || [ -z "${REALITY_PUB:-}" ]; then
    keypair=$("$XT_SB" generate reality-keypair 2>/dev/null)
    priv=$(printf '%s\n' "$keypair" | awk -F': ' '/PrivateKey/{print $2}')
    pub=$(printf '%s\n' "$keypair" | awk -F': ' '/PublicKey/{print $2}')
    python3 - "$XT_ENV" "$priv" "$pub" <<'PY'
import sys
p, priv, pub = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(p).read().splitlines()
out = []
for l in lines:
    if l.startswith("REALITY_PRIV="): l = "REALITY_PRIV=" + priv
    elif l.startswith("REALITY_PUB="): l = "REALITY_PUB=" + pub
    out.append(l)
open(p, "w").write("\n".join(out) + "\n")
PY
    load_env
  fi
}

verify_all() {
  local base="$1"
  local local_url="http://127.0.0.1:${XT_SUB_PORT}/sub/${XT_TOKEN}"
  systemctl is-active --quiet "$XT_SERVICE" || { bad "服务 ${XT_SERVICE} 未运行"; return 1; }
  systemctl is-active --quiet nginx || { bad "nginx 未运行"; return 1; }
  curl -fsS --max-time 5 "$local_url.yaml" >/dev/null 2>&1 || { bad "订阅端口 $XT_SUB_PORT 不可访问"; return 1; }
  curl -fsS --max-time 5 "$local_url" >/dev/null 2>&1 || { bad "订阅自动识别入口不可访问"; return 1; }
  curl -fsS --max-time 5 "$local_url.txt" >/dev/null 2>&1 || true
  return 0
}

open_firewall() {
  local p
  if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -qi "status: active"; then
    for p in 80 "$XT_SUB_PORT" "$P_VLESS" "$P_ANYTLS" "$P_TROJAN" "$P_VMESS" "$P_SS"; do
      ufw allow "$p"/tcp >/dev/null 2>&1 || true
    done
    for p in "$P_HY2" "$P_TUIC"; do
      ufw allow "$p"/udp >/dev/null 2>&1 || true
    done
  fi
  if command -v firewall-cmd >/dev/null 2>&1 && firewall-cmd --state >/dev/null 2>&1; then
    for p in 80 "$XT_SUB_PORT" "$P_VLESS" "$P_ANYTLS" "$P_TROJAN" "$P_VMESS" "$P_SS"; do
      firewall-cmd --permanent --add-port="$p"/tcp >/dev/null 2>&1 || true
    done
    for p in "$P_HY2" "$P_TUIC"; do
      firewall-cmd --permanent --add-port="$p"/udp >/dev/null 2>&1 || true
    done
    firewall-cmd --reload >/dev/null 2>&1 || true
  fi
  return 0
}

install_self() {
  local self=/usr/local/bin/xiaotian
  local raw="https://raw.githubusercontent.com/DangXiaoTian/xiaoTian-script/main/xiaotian.sh"
  if [ -f "$0" ] && [ -s "$0" ] && head -c 2 "$0" 2>/dev/null | grep -q '#!'; then
    install -m 755 "$0" "$self" 2>/dev/null || true
  fi
  if [ ! -s "$self" ]; then
    curl -fsSL --max-time 30 "$raw" -o "$self" 2>/dev/null || true
    [ -s "$self" ] && chmod 755 "$self"
  fi
  [ -s "$self" ] && ln -sf "$self" /usr/local/bin/xt 2>/dev/null || true
  return 0
}

print_final() {
  local base; base=$(sub_base)
  printf '\n   %s\n' "$(grad_rule 64)"
  printf '\n   %s%s安装完成 · 已就绪%s\n\n' "$BOLD" "$GREEN" "$RESET"
  card_open "订阅地址"
  card_line "${BOLD}一条订阅${RESET} ${DIM}（Clash · 小火箭 · v2rayNG · NekoBox 通用）${RESET}"
  card_line "${CYAN}$base${RESET}"
  card_line ""
  card_line "${SLATE}$(pad_lab '单节点 / 各客户端地址')${RESET}${AMBER}xiaotian${RESET}${SLATE}  菜单里查看${RESET}"
  card_close
  printf '\n   %s扫码导入（一条订阅）%s\n\n' "$BOLD$WHITE" "$RESET"
  qr_print "$base"
  printf '\n   %sNekoBox 提示%s  %s扫码只识别单节点：请用菜单 2 的单节点二维码；订阅请走 分组 → 新建分组 → 订阅 粘贴上方链接%s\n' "$BOLD$WHITE" "$RESET" "$SLATE" "$RESET"
  printf '\n'
}

do_install() {
  need_root
  init_theme
  clear_screen
  banner
  detect_pm
  STEP=0
  STEP_TOTAL=6
  printf '\n   %s全自动安装%s  %s无需任何输入，约 1–2 分钟%s  %sฅ^•ﻌ•^ฅ%s\n' \
    "$BOLD$WHITE" "$RESET" "$SLATE" "$RESET" "$PINK" "$RESET"

  local arch; arch=$(uname -m)
  case "$arch" in
    x86_64|amd64) SB_ARCH=amd64 ;;
    aarch64|arm64) SB_ARCH=arm64 ;;
    armv7l) SB_ARCH=armv7 ;;
    *) SB_ARCH=amd64 ;;
  esac

  step "环境检查"
  if [ "$PM" = "none" ]; then
    bad "未找到 apt / dnf / yum，无法安装依赖"
    exit 1
  fi
  spin "系统 $(. /etc/os-release 2>/dev/null; printf '%s' "${PRETTY_NAME:-Linux}") · $(uname -m)" true

  step "安装依赖"
  spin "刷新软件源索引" update_index
  spin "安装 curl / openssl / python3 / qrencode / nginx" install_deps

  step "安装 sing-box 内核"
  spin "下载并安装 sing-box" install_core || { bad "sing-box 下载失败（可设置 XIAOTIAN_GH_MIRROR 加速镜像重试）"; exit 1; }
  spin "校验内核版本 $( "$XT_SB" version 2>/dev/null | head -n 1 | awk '{print $3}' )" "$XT_SB" version

  step "生成凭据与配置"
  write_gen
  spin "生成随机凭据与自签证书" gen_cert
  spin "写入节点配置与凭据" gen_env_step
  spin "生成 sing-box 配置并校验" bash -c "python3 '$XT_GEN' config && '$XT_SB' check -c '$XT_CFG'" || die "生成配置失败，安装中止"
  spin "生成订阅文件与二维码" python3 "$XT_GEN" subs || die "生成订阅失败，安装中止"

  step "启动服务"
  write_unit
  spin "启动 ${XT_SERVICE}" bash -c "systemctl enable --now '$XT_SERVICE' >/dev/null 2>&1; systemctl restart '$XT_SERVICE'" || die "sing-box 启动失败，安装中止"
  spin "重载 nginx" bash -c "nginx -t >/dev/null 2>&1 && systemctl enable --now nginx >/dev/null 2>&1 && systemctl reload nginx || (systemctl restart nginx)" || die "nginx 配置或重启失败，安装中止"
  spin "开启 BBR 与网络调优" bbR
  spin "放行防火墙端口" open_firewall

  load_env
  step "验证"
  local base; base=$(sub_base)
  spin "校验订阅服务与端口" verify_all "$base" || die "订阅服务自检未通过（$base）"

  install_self

  print_final
  if [ -t 0 ] && [ -t 1 ]; then
    printf '   %s检测 IP 质量 / 流媒体 / AI 解锁？%s  %s[回车 = 开始检测 · n = 跳过]%s ' "$BOLD$WHITE" "$RESET" "$SLATE" "$RESET"
    local yn=""
    read -r yn || yn="n"
    printf '\n'
    case "$yn" in
      ""|y|Y|yes|YES|是) do_ipcheck ;;
    esac
    pause_enter "按回车进入管理菜单"
    clear_screen
    menu
  fi
}

# ---------------------------------------------------------------------------
#  IP 质量 / 流媒体 / AI 解锁检测
# ---------------------------------------------------------------------------
# AI 与 IP 类型补充：ipok.io 开源接口
ipok_summary() {
  local js="/tmp/xt-ipok-$$.json"
  curl -fsSL --max-time 20 "https://ipok.io/api/ip" -o "$js" 2>/dev/null || { rm -f "$js"; return 1; }
  XT_C="$C_ON" python3 - "$js" <<'PY'
import json, os, sys, unicodedata
try:
    d = json.load(open(sys.argv[1], encoding="utf-8"))
except Exception:
    sys.exit(1)
on = os.environ.get("XT_C") == "1"
def col(rgb, s):
    return "\033[38;2;%sm%s\033[0m" % (rgb, s) if on else s
MINT = "94;234;212"; AMBER = "252;211;77"; SLATE = "148;163;184"
WHITE = "226;232;240"; GREEN = "52;211;153"; RED = "248;113;113"
def wid(s):
    return sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in s)
def row(label, val):
    print("   " + col(SLATE, label + " " * max(1, 11 - wid(label))) + val)
def sv(v, default="-"):
    return str(v) if v not in (None, "") else default
g = d.get("geo") or {}
tmap = {"residential": "住宅 IP", "hosting": "机房 IP", "mobile": "移动 IP",
        "business": "商业 IP", "datacenter": "机房 IP"}
nmap = {"native": "原生", "broadcast": "广播", "unknown": "未知"}
typ = tmap.get(str(d.get("ipType") or "").lower(), sv(d.get("ipType")))
nat = nmap.get(str(d.get("nativeType") or "").lower(), sv(d.get("nativeType")))
try:
    rv = int(d.get("risk"))
    rc = GREEN if rv < 15 else (AMBER if rv < 50 else RED)
    risk = col(rc, "%d/100" % rv)
except Exception:
    risk = sv(d.get("risk"))
print("   " + col(MINT, "✦ IP 概况") + col(SLATE, " · ipok.io 实时检测") + "\n")
row("地址", col(WHITE, sv(g.get("ip"))))
loc = " / ".join([x for x in (g.get("country"), g.get("city")) if x]) or "-"
row("位置", loc)
row("ASN", (sv(g.get("asn")) + "  " + sv(g.get("asName") or g.get("isp"), "")).strip())
row("类型", "%s · %s · 风险 %s" % (typ, nat, risk))
sigs = d.get("signals") or []
if isinstance(sigs, str):
    sigs = [sigs]
if sigs:
    row("标记", ", ".join(str(s) for s in sigs[:8]))
svc = {}
for s in (d.get("services") or []):
    if isinstance(s, dict):
        svc[s.get("key")] = s.get("status")
parts = []
for k, nm in (("chatgpt", "ChatGPT"), ("claude", "Claude"), ("gemini", "Gemini")):
    st = svc.get(k)
    if st == "available":
        parts.append(col(GREEN, nm + " 解锁"))
    elif st == "blocked":
        parts.append(col(RED, nm + " 不可用"))
    elif st:
        parts.append(col(SLATE, nm + " " + str(st)))
    else:
        parts.append(col(SLATE, nm + " 未知"))
row("AI 解锁", "   ".join(parts))
sc = {}
for s in (d.get("scenarios") or []):
    if isinstance(s, dict):
        sc[s.get("key")] = s.get("stars")
sp = []
for k, nm in (("tiktok", "TikTok"), ("netflix", "Netflix"), ("ai", "AI"),
              ("ecommerce", "电商"), ("social", "社媒"), ("paypal", "PayPal")):
    if k in sc:
        try:
            n = max(0, min(5, int(sc[k])))
        except Exception:
            n = 0
        sp.append("%s %s%s" % (nm, "★" * n, "☆" * (5 - n)))
if sp:
    row("场景", "  ".join(sp))
PY
  local rc=$?
  rm -f "$js"
  return $rc
}

do_ipcheck() {
  need_root
  init_theme
  load_env >/dev/null 2>&1 || true
  printf '\n   %s●%s  %sIP 质量 · 流媒体 · AI 解锁检测%s\n' "$MINT" "$RESET" "$BOLD$WHITE" "$RESET"
  printf '   %s① xykt/IPQuality（开源综合体检）   %s② ipok.io（AI 与 IP 类型补充）%s\n\n' "$SLATE" "$RESET" "$RESET"
  command -v curl >/dev/null 2>&1 || { warn "缺少 curl，无法检测"; return 1; }
  local fam="-4"
  if ! ip -4 route show default 2>/dev/null | grep -q .; then fam="-6"; fi
  mkdir -p "$(dirname "$IPCHECK_BIN")"
  if [ ! -s "$IPCHECK_BIN" ] || [ -n "$(find "$IPCHECK_BIN" -mmin +1440 2>/dev/null)" ]; then
    if curl -fsSL --max-time 40 "$IPCHECK_URL" -o "$IPCHECK_BIN.tmp" 2>/dev/null && [ -s "$IPCHECK_BIN.tmp" ]; then
      mv "$IPCHECK_BIN.tmp" "$IPCHECK_BIN"
    else
      rm -f "$IPCHECK_BIN.tmp"
    fi
  fi
  if [ -s "$IPCHECK_BIN" ]; then
    local rep="/tmp/xt-ipquality-$$.ansi"
    printf '   %s▸ 综合体检运行中（约 2–3 分钟，结束后一次展示）%s\n\n' "$VIOLET" "$RESET"
    bash "$IPCHECK_BIN" "$fam" -y -p -o "$rep" >/dev/null 2>&1 || true
    if [ -s "$rep" ]; then
      tr -d '\r' <"$rep"
      rm -f "$rep"
    else
      warn "xykt/IPQuality 未产出报告"
    fi
  else
    warn "xykt/IPQuality 下载失败，跳过综合体检"
  fi
  printf '\n'
  ipok_summary || warn "ipok.io 查询失败（网络或接口变动）"
  printf '\n'
}

# ---------------------------------------------------------------------------
#  展示
# ---------------------------------------------------------------------------
status_card() {
  load_env || return 1
  local st core since now dur
  if systemctl is-active --quiet "$XT_SERVICE" 2>/dev/null; then st="${GREEN}● 运行中${RESET}"; else st="${RED}● 已停止${RESET}"; fi
  core=$("$XT_SB" version 2>/dev/null | head -n 1 | awk '{print $3}')
  since=$(systemctl show -p ActiveEnterTimestamp --value "$XT_SERVICE" 2>/dev/null)
  if [ -n "$since" ]; then
    local s; s=$(date -d "$since" +%s 2>/dev/null || echo 0)
    now=$(date +%s)
    if [ "$s" -gt 0 ]; then dur=$(((now - s) / 3600))"h "$(((now - s) % 3600 / 60))"m"; fi
  fi
  printf '\n'
  row "服务器" "${BOLD}$XT_IP${RESET}"
  row "核心"   "sing-box ${core:-?}   $st   ${DIM}${dur:-0h 0m}${RESET}"
  row "协议"   "VLESS-Reality · Hysteria2 · TUIC · AnyTLS · Trojan · VMess · SS"
  row "端口"   "${SLATE}${P_VLESS}/tcp  ${P_HY2}/udp  ${P_TUIC}/udp  ${P_ANYTLS}  ${P_TROJAN}  ${P_VMESS}  ${P_SS}${RESET}"
  row "订阅"   "${CYAN}http://$XT_IP:$XT_SUB_PORT/sub/$XT_TOKEN${RESET}"
}

show_sub() {
  load_env || die "还没安装，先运行：bash $0 install"
  init_theme
  local base; base=$(sub_base)
  printf '\n'
  card_open "订阅地址"
  card_line "${BOLD}一条订阅${RESET} ${DIM}（Clash · 小火箭 · v2rayNG · NekoBox 通用）${RESET}"
  card_line "${CYAN}$base${RESET}"
  card_line ""
  card_line "${SLATE}$(pad_lab '单节点 / 各客户端地址')${RESET}${AMBER}xiaotian nodes${RESET}${SLATE} / ${RESET}${AMBER}xiaotian urls${RESET}"
  card_close
  printf '\n   %s扫码导入（一条订阅）%s\n\n' "$BOLD$WHITE" "$RESET"
  qr_print "$base"
  printf '\n   %sNekoBox 提示%s  %s扫码只识别单节点：请用菜单 2 的单节点二维码；订阅请走 分组 → 新建分组 → 订阅 粘贴上方链接%s\n' "$BOLD$WHITE" "$RESET" "$SLATE" "$RESET"
  printf '\n'
}

show_nodes() {
  load_env || die "还没安装，先运行：bash $0 install"
  init_theme
  sect "单节点二维码"
  local limit="${1:-99}" n=0 name uri
  if [ ! -f "$XT_NODES" ]; then python3 "$XT_GEN" subs >/dev/null 2>&1 || true; fi
  while IFS="$(printf '\t')" read -r name uri; do
    [ -n "$name" ] || continue
    n=$((n + 1))
    [ "$n" -le "$limit" ] || break
    printf '\n   %s◆ %s%s%s\n' "$CYAN" "$BOLD$WHITE" "$name" "$RESET"
    printf '   %s%s%s\n\n' "$SLATE" "$uri" "$RESET"
    qr_print "$uri"
  done < "$XT_NODES"
  printf '\n'
}

show_client_urls() {
  load_env || die "还没安装，先运行：bash $0 install"
  init_theme
  local base; base=$(sub_base)
  printf '\n'
  card_open "各客户端订阅地址"
  card_line "${AMBER}Clash Verge Rev / mihomo / FlClash / Clash Meta for Android / Stash / Surge${RESET}"
  card_line "  ${CYAN}$base.yaml${RESET}"
  card_line ""
  card_line "${AMBER}旧版 Clash for Windows / Clash for Android（仅 Trojan + VMess）${RESET}"
  card_line "  ${CYAN}$base-legacy.yaml${RESET}"
  card_line ""
  card_line "${AMBER}Shadowrocket 小火箭 / NekoBox / Hiddify${RESET}"
  card_line "  ${CYAN}$base.txt${RESET}"
  card_line ""
  card_line "${AMBER}v2rayNG / v2rayN（Xray 内核：VLESS-Reality / VMess / Trojan / SS）${RESET}"
  card_line "  ${CYAN}$base-v2ray.txt${RESET}"
  card_line ""
  card_line "${AMBER}sing-box 官方客户端${RESET}"
  card_line "  ${CYAN}$base.json${RESET}"
  card_close
  printf '\n'
  printf '   %s安卓提示%s  %s旧版 Clash for Android 用 -legacy.yaml；新版用 FlClash / Clash Meta for Android（.yaml）；v2rayNG / Surfboard 用 -v2ray.txt；NekoBox / Hiddify / 小火箭 用 .txt\n' "$BOLD$WHITE" "$RESET" "$SLATE"
  printf '   %sNekoBox 订阅%s  %s分组 → 新建分组 → 订阅 → 粘贴 %s（扫码只认单节点：菜单 2）%s\n' "$BOLD$WHITE" "$RESET" "$SLATE" "$base.txt" "$RESET"
  printf '   %s手机打不开订阅%s  %s先查云厂商安全组是否放行 TCP %s 与节点端口；Hysteria2/TUIC 走 UDP，网络封 UDP 时换 Reality / Trojan%s\n' "$BOLD$WHITE" "$RESET" "$SLATE" "$XT_SUB_PORT" "$RESET"
  printf '\n'
}

status_full() {
  load_env || die "还没安装，先运行：bash $0 install"
  init_theme
  sect "服务状态"
  status_card
  if systemctl is-active --quiet "$XT_SERVICE" 2>/dev/null; then
    ok "核心服务 ${XT_SERVICE} 正常"
  else
    warn "核心服务 ${XT_SERVICE} 未运行（systemctl status ${XT_SERVICE}）"
  fi
  if systemctl is-active --quiet nginx 2>/dev/null; then ok "nginx 正常"; else warn "nginx 未运行"; fi
  local nup; nup=$(ss -lntup 2>/dev/null | grep -c "sing-box" || true)
  row "监听" "${nup} 个端口在听"
}

# ---------------------------------------------------------------------------
#  管理
# ---------------------------------------------------------------------------
manage_menu() {
  load_env || return 1
  init_theme
  local ans c c2 keypair priv pub sid ip
  while true; do
    clear_screen
    banner
    sect "管理"
    printf '   %s1%s  重启服务        %s2%s  重新生成凭据（客户端需重新导入）\n' "$MINT" "$RESET" "$MINT" "$RESET"
    printf '   %s3%s  更换订阅 token  %s4%s  查看各客户端地址\n' "$MINT" "$RESET" "$MINT" "$RESET"
    printf '   %s5%s  卸载全部        %s0%s  返回\n\n' "$MINT" "$RESET" "$MINT" "$RESET"
    printf '   %s❯%s 选择: ' "$MINT" "$RESET"
    read -r ans || return 0
    case "$ans" in
      1)
        clear_screen
        status_card
        systemctl restart "$XT_SERVICE" && ok "已重启 ${XT_SERVICE}" || warn "重启失败"
        pause_enter
        ;;
      2)
        clear_screen
        printf '   %s确认重新生成全部凭据？旧订阅将失效 (y/N): %s' "$AMBER" "$RESET"
        read -r c || c=n
        if [ "$c" = "y" ] || [ "$c" = "Y" ]; then
          ip=$(detect_ip)
          [ -n "$ip" ] || ip="$XT_IP"
          keypair=$("$XT_SB" generate reality-keypair 2>/dev/null)
          priv=$(printf '%s\n' "$keypair" | awk -F': ' '/PrivateKey/{print $2}')
          pub=$(printf '%s\n' "$keypair" | awk -F': ' '/PublicKey/{print $2}')
          sid=$(openssl rand -hex 4)
          REALITY_PRIV="$priv" REALITY_PUB="$pub" SHORT_ID="$sid" CORE_TAG="${CORE_TAG:-v1.14.9}" \
            P_SUB="$XT_SUB_PORT" P_VLESS="$P_VLESS" P_HY2="$P_HY2" P_TUIC="$P_TUIC" \
            P_ANYTLS="$P_ANYTLS" P_TROJAN="$P_TROJAN" P_VMESS="$P_VMESS" P_SS="$P_SS" \
            python3 "$XT_GEN" init-env "$XT_ENV" "$ip" --force
          python3 "$XT_GEN" all
          "$XT_SB" check -c "$XT_CFG" >/dev/null 2>&1 && systemctl restart "$XT_SERVICE"
          nginx -t >/dev/null 2>&1 && systemctl reload nginx
          load_env
          ok "凭据已更新，请重新导入订阅"
        fi
        pause_enter
        ;;
      3)
        clear_screen
        python3 "$XT_GEN" retoken >/dev/null 2>&1
        "$XT_SB" check -c "$XT_CFG" >/dev/null 2>&1 || true
        systemctl restart "$XT_SERVICE" >/dev/null 2>&1 || true
        nginx -t >/dev/null 2>&1 && systemctl reload nginx >/dev/null 2>&1 || true
        load_env
        ok "订阅 token 已更换：${CYAN}$(sub_base)${RESET}"
        pause_enter
        ;;
      4) clear_screen; show_client_urls; pause_enter ;;
      5)
        clear_screen
        printf '   %s确认卸载工藤小天脚本全部内容？(y/N): %s' "$AMBER" "$RESET"
        read -r c2 || c2=n
        if [ "$c2" = "y" ] || [ "$c2" = "Y" ]; then do_uninstall; exit 0; fi
        pause_enter
        ;;
      0|q|Q) return ;;
    esac
  done
}

do_uninstall() {
  need_root
  init_theme
  systemctl disable --now "$XT_SERVICE" >/dev/null 2>&1 || true
  rm -f "/etc/systemd/system/${XT_SERVICE}.service"
  systemctl daemon-reload >/dev/null 2>&1 || true
  rm -f "$XT_NGINX_CONF"
  if command -v nginx >/dev/null 2>&1; then nginx -t >/dev/null 2>&1 && systemctl reload nginx >/dev/null 2>&1 || true; fi
  rm -rf "$XT_HOME" "$XT_WEB" /usr/local/bin/xiaotian /usr/local/bin/xt /usr/local/bin/sing-box /etc/sysctl.d/99-xt.conf
  ok "已卸载（nginx 保留）"
}

home_page() {
  init_theme
  local ans
  while true; do
    clear_screen
    banner
    sect "尚未安装"
    printf '   %s本机还没有安装 xiaoTian Proxy Suite。%s\n\n' "$SLATE" "$RESET"
    printf '   %s按 %s回车%s 开始自动安装（约 1–2 分钟）%s\n' "$SLATE" "$BOLD$AMBER" "$RESET$SLATE" "$RESET"
    printf '   %s输入 %sn%s 退出%s\n\n' "$SLATE" "$AMBER" "$RESET" "$RESET"
    printf '   %s❯%s ' "$MINT" "$RESET"
    read -r ans || return 0
    case "$ans" in
      "") clear_screen; do_install; return ;;
      n|N|q|Q) return ;;
    esac
  done
}

menu() {
  load_env || return 1
  init_theme
  local ans
  while true; do
    clear_screen
    banner
    status_card
    printf '\n   %s1%s 订阅二维码     %s2%s 单节点二维码     %s3%s 各客户端地址\n' "$MINT" "$RESET" "$MINT" "$RESET" "$MINT" "$RESET"
    printf '   %s4%s 服务状态       %s5%s 管理             %s6%s IP 质量检测\n' "$MINT" "$RESET" "$MINT" "$RESET" "$MINT" "$RESET"
    printf '   %s0%s 退出\n\n' "$MINT" "$RESET"
    printf '   %s❯%s 选择: ' "$MINT" "$RESET"
    read -r ans || break
    case "$ans" in
      1) clear_screen; show_sub; pause_enter ;;
      2) clear_screen; show_nodes "${NODES_LIMIT:-99}"; pause_enter ;;
      3) clear_screen; show_client_urls; pause_enter ;;
      4) clear_screen; status_full; pause_enter ;;
      5) clear_screen; manage_menu ;;
      6) clear_screen; do_ipcheck; printf '\n'; pause_enter ;;
      0|q|Q) break ;;
    esac
  done
}

usage() {
  cat <<EOF
工藤小天脚本 · xiaoTian Proxy Suite（命令：xiaotian，简写 xt）

  xiaotian              打开管理菜单（未安装时显示首页，回车后安装）
  xiaotian install      全自动安装（零输入）
  xiaotian status       状态
  xiaotian sub          订阅地址 + 二维码
  xiaotian nodes [N]    单节点链接 + 二维码（可限制前 N 个）
  xiaotian urls         各客户端订阅地址（含安卓说明）
  xiaotian ip           检测 IP 质量 / 流媒体 / AI 解锁
  xiaotian restart      重启核心
  xiaotian uninstall    卸载

客户端导入：
  Clash Verge / mihomo / FlClash / Clash Meta for Android   <订阅>.yaml
  旧版 Clash for Windows / Clash for Android               <订阅>-legacy.yaml
  Shadowrocket / NekoBox / Hiddify                         <订阅>.txt
  v2rayNG / v2rayN / Surfboard（Xray 内核）                <订阅>-v2ray.txt
  sing-box 官方                                            <订阅>.json

环境变量：
  XIAOTIAN_COLOR=always|never|auto   颜色开关（默认 auto）
  XIAOTIAN_GH_MIRROR=<前缀>          GitHub 下载加速（例：https://ghproxy.net/https://github.com）
EOF
}

# ---------------------------------------------------------------------------
#  入口
# ---------------------------------------------------------------------------
main() {
  local sub="" no_color_flag=""
  local args=()
  local a
  for a in "$@"; do
    case "$a" in
      --color=*) COLOR_MODE="${a#--color=}" ;;
      --color) COLOR_MODE=always ;;
      --no-color) COLOR_MODE=never ;;
      -y|--yes) ;;
      *) args+=("$a") ;;
    esac
  done
  sub="${args[0]:-}"
  init_theme
  case "$sub" in
    "") if is_installed; then menu; else home_page; fi ;;
    install|i) do_install ;;
    status) status_full ;;
    sub|qr|suburl|links) show_sub ;;
    nodes) show_nodes "${args[1]:-99}" ;;
    urls|clients) show_client_urls ;;
    ip|check|ipcheck) do_ipcheck ;;
    restart) need_root; systemctl restart "$XT_SERVICE" && ok "已重启" ;;
    uninstall) do_uninstall ;;
    menu) menu ;;
    -h|--help|help) usage ;;
    -v|--version) echo "xiaoTian Proxy Suite" ;;
    *) usage ;;
  esac
}

main "$@"
