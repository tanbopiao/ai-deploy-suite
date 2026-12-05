#!/usr/bin/env bash
# precheck.sh — SoduWork 标准部署 · 环境探测（步骤 0）
# 输出探测表；全部通过返回 0，缺依赖返回 1。只读探测，不改环境。
set -uo pipefail

FAIL=0
say() { printf '%s\n' "$*"; }

say "== SoduWork 部署环境探测 =="

# 操作系统
say "OS        : $(uname -s) $(uname -r 2>/dev/null | cut -c1-20)"

# Python >= 3.10
if command -v python3 >/dev/null 2>&1; then
  PYV=$(python3 -c 'import sys;print(".".join(map(str,sys.version_info[:3])))' 2>/dev/null || echo "?")
  say "Python    : $PYV"
  python3 -c 'import sys;sys.exit(0 if sys.version_info>=(3,10) else 1)' || { say "  !! 需要 Python >= 3.10"; FAIL=1; }
else
  say "Python    : 缺失 (!! 需要 >= 3.10)"; FAIL=1
fi

# Node >= 18（管理页面构建用）
if command -v node >/dev/null 2>&1; then
  NDV=$(node --version 2>/dev/null)
  say "Node.js   : $NDV"
  NODE_MAJOR=$(node --version 2>/dev/null | sed 's/^v//' | cut -d. -f1)
  [ -n "$NODE_MAJOR" ] && [ "$NODE_MAJOR" -lt 18 ] 2>/dev/null && { say "  !! 需要 Node >= 18"; FAIL=1; }
else
  say "Node.js   : 缺失 (!! 需要 >= 18)"; FAIL=1
fi

# git
if command -v git >/dev/null 2>&1; then
  say "git       : $(git --version 2>/dev/null | cut -d' ' -f3)"
else
  say "git       : 缺失"; FAIL=1
fi

# curl（验收探测用）
command -v curl >/dev/null 2>&1 && say "curl      : $(curl --version 2>/dev/null | head -1 | cut -d' ' -f2)" || { say "curl      : 缺失"; FAIL=1; }

# 磁盘余量（建议 >= 5GB）
if command -v df >/dev/null 2>&1; then
  AVAIL=$(df -PG . 2>/dev/null | awk 'NR==2{print $5}')
  say "磁盘可用  : ${AVAIL:-?}（建议 >= 5G）"
fi

# 端口占用预检（默认 18989）
PORT="${SODUWORK_PORT:-18989}"
if command -v ss >/dev/null 2>&1; then
  if ss -ltn 2>/dev/null | grep -q ":${PORT} "; then
    say "端口 ${PORT}: 已被占用 (!! 部署前需释放或改 SODUWORK_PORT)"; FAIL=1
  else
    say "端口 ${PORT}: 空闲"
  fi
fi

if [ "$FAIL" -eq 0 ]; then
  say "== 探测通过 =="
  exit 0
else
  say "== 探测未通过，先补齐上述缺项再部署 =="
  exit 1
fi
