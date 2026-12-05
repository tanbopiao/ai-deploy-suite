#!/usr/bin/env bash
# verify.sh — SoduWork 标准部署 · 验收探测（交付前跑，全绿才出回执）
# 用法: ./verify.sh [--port PORT] [--dir PATH]
set -uo pipefail
PORT="${SODUWORK_PORT:-18989}"
DIR="$HOME/soduwork"
while [ $# -gt 0 ]; do
  case "$1" in
    --port) PORT="$2"; shift 2;;
    --dir)  DIR="$2"; shift 2;;
    *) shift;;
  esac
done

PASS=0; TOTAL=0
# 约定：探测命令退出码 0 = 通过
chk() { TOTAL=$((TOTAL+1)); if [ "$2" = "0" ]; then printf '  [PASS] %s\n' "$1"; PASS=$((PASS+1)); else printf '  [FAIL] %s\n' "$1"; fi; }

echo "== SoduWork 部署验收探测 =="

HTTP=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}" 2>/dev/null || echo 000)
[ "$HTTP" = "200" ]; chk "管理页 http://127.0.0.1:${PORT} 返回 200（实测 $HTTP）" $?

if command -v ss >/dev/null 2>&1; then
  ss -ltn 2>/dev/null | grep -qE ":${PORT}([[:space:]]|$)"
  RC=$?
  if [ "$RC" -ne 0 ]; then
    # ss 看不到时（容器/命名空间限制）用真实连接探测兜底
    (exec 3<>"/dev/tcp/127.0.0.1/${PORT}") 2>/dev/null; RC=$?
  fi
  chk "端口 ${PORT} 可监听可连接" $RC
else
  (exec 3<>"/dev/tcp/127.0.0.1/${PORT}") 2>/dev/null; chk "端口 ${PORT} 可连接" $?
fi

DATA_DIR=$(find "$HOME/.local/share/soduwork" -maxdepth 2 -name startup.log 2>/dev/null | head -1 | xargs -r dirname)
[ -n "$DATA_DIR" ]; chk "数据目录存在（${DATA_DIR:-未找到}）" $?

[ -f "$DATA_DIR/startup.log" ]; chk "全量安装日志在位（startup.log）" $?

[ -d "$DIR" ]; chk "源码目录在位（$DIR）" $?

echo "== 结果: $PASS / $TOTAL 通过 =="
[ "$PASS" -eq "$TOTAL" ] && exit 0 || exit 1
