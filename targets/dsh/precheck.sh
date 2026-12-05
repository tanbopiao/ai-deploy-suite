#!/usr/bin/env bash
# DSH (DeepSeek Harness) 私有化部署 - 环境探测
# 用法: bash precheck.sh   （只探测，不改环境）
set -u
FAIL=0
pass() { echo "[PASS] $1"; }
fail() { echo "[FAIL] $1"; FAIL=1; }

echo "== DSH 部署环境探测 $(date -u '+%Y-%m-%d %H:%M UTC') =="

# 1. 操作系统
if command -v uname >/dev/null 2>&1; then
  pass "操作系统: $(uname -s) $(uname -r 2>/dev/null)"
else
  fail "无法识别操作系统"
fi

# 2. Node.js >= 20
NODE_OK=0
if command -v node >/dev/null 2>&1; then
  NODE_VER=$(node -v 2>/dev/null | sed 's/^v//')
  NODE_MAJOR=${NODE_VER%%.*}
  if [ "${NODE_MAJOR:-0}" -ge 20 ] 2>/dev/null; then
    pass "Node.js v${NODE_VER} (>= 20)"
    NODE_OK=1
  else
    fail "Node.js 版本过低: v${NODE_VER}，需要 >= 20"
  fi
else
  fail "未安装 Node.js（需要 >= 20，建议 20 LTS）"
fi

# 3. npm
if command -v npm >/dev/null 2>&1; then
  pass "npm $(npm -v 2>/dev/null)"
else
  fail "未安装 npm（随 Node.js 安装）"
fi

# 4. 端口 3080
if command -v ss >/dev/null 2>&1; then
  if ss -ltn 2>/dev/null | grep -q ':3080 '; then
    fail "端口 3080 已被占用（DSH Web UI 默认端口）"
  else
    pass "端口 3080 空闲"
  fi
elif command -v netstat >/dev/null 2>&1; then
  if netstat -ltn 2>/dev/null | grep -q ':3080 '; then
    fail "端口 3080 已被占用"
  else
    pass "端口 3080 空闲"
  fi
else
  echo "[WARN] 无 ss/netstat，跳过端口检查"
fi

# 5. 磁盘空间 >= 2GB（当前目录所在分区）
if command -v df >/dev/null 2>&1; then
  AVAIL_KB=$(df -Pk . 2>/dev/null | awk 'NR==2{print $4}')
  if [ "${AVAIL_KB:-0}" -ge 2097152 ] 2>/dev/null; then
    pass "磁盘可用空间 >= 2GB"
  else
    fail "磁盘可用空间不足 2GB（当前约 $(( ${AVAIL_KB:-0} / 1048576 ))GB）"
  fi
fi

# 6. 网络：npm registry 可达
if command -v curl >/dev/null 2>&1; then
  CODE=$(curl -s -o /dev/null -m 10 -w '%{http_code}' https://registry.npmjs.org/ 2>/dev/null)
  if [ "$CODE" = "200" ] || [ "$CODE" = "301" ] || [ "$CODE" = "302" ]; then
    pass "npm registry 可达"
  else
    fail "npm registry 不可达（HTTP $CODE）"
  fi
else
  fail "缺少 curl，无法探测网络"
fi

echo "== 探测结束 =="
if [ "$FAIL" -eq 0 ]; then
  echo "结论: 全部通过，可以执行 deploy.sh"
else
  echo "结论: 存在未通过项，请先处理后再部署"
fi
exit $FAIL
