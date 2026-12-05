#!/usr/bin/env bash
# openJiuwen（九问）私有化部署 - 环境探测
# 用法: bash precheck.sh   （只探测，不改环境）
set -u
FAIL=0
pass() { echo "[PASS] $1"; }
fail() { echo "[FAIL] $1"; FAIL=1; }

echo "== openJiuwen 部署环境探测 $(date -u '+%Y-%m-%d %H:%M UTC') =="

# 1. 操作系统
if command -v uname >/dev/null 2>&1; then
  pass "操作系统: $(uname -s) $(uname -r 2>/dev/null)"
else
  fail "无法识别操作系统"
fi

# 2. Python 3.11–3.13
PY_OK=0
if command -v python3 >/dev/null 2>&1; then
  PY_VER=$(python3 -c 'import sys;print("%d.%d"%sys.version_info[:2])' 2>/dev/null)
  PY_MAJOR=${PY_VER%%.*}; PY_MINOR=${PY_VER#*.}
  if [ "${PY_MAJOR:-0}" -eq 3 ] 2>/dev/null && [ "${PY_MINOR:-0}" -ge 11 ] 2>/dev/null && [ "${PY_MINOR:-0}" -le 13 ] 2>/dev/null; then
    pass "Python ${PY_VER} (3.11–3.13)"
    PY_OK=1
  else
    fail "Python 版本 ${PY_VER:-未知}，需要 3.11–3.13"
  fi
else
  fail "未安装 python3（需要 3.11–3.13）"
fi

# 3. pip（必须能被当前 python3 调用）
if python3 -m pip --version >/dev/null 2>&1; then
  pass "pip 可用 ($(python3 -m pip --version 2>/dev/null | awk '{print $2}'))"
elif python3 -m ensurepip --version >/dev/null 2>&1; then
  echo "[WARN] 当前 Python 缺 pip，但支持 ensurepip，deploy.sh 会自动补装"
else
  fail "当前 Python 无法使用 pip（python3 -m pip 不可用且不支持 ensurepip）"
fi

# 4. Docker（可选，部署完整平台 Studio 用）
if command -v docker >/dev/null 2>&1; then
  pass "Docker 已安装（可选部署完整平台）"
else
  echo "[WARN] 未安装 Docker：SDK 方式不受影响；如需可视化编排台（Agent Studio）完整平台，建议安装 Docker"
fi

# 5. 磁盘空间 >= 5GB
if command -v df >/dev/null 2>&1; then
  AVAIL_KB=$(df -Pk . 2>/dev/null | awk 'NR==2{print $4}')
  if [ "${AVAIL_KB:-0}" -ge 5242880 ] 2>/dev/null; then
    pass "磁盘可用空间 >= 5GB"
  else
    fail "磁盘可用空间不足 5GB（当前约 $(( ${AVAIL_KB:-0} / 1048576 ))GB）"
  fi
fi

# 6. 网络：PyPI 可达
if command -v curl >/dev/null 2>&1; then
  CODE=$(curl -s -o /dev/null -m 10 -w '%{http_code}' https://pypi.org/simple/ 2>/dev/null)
  if [ "$CODE" = "200" ] || [ "$CODE" = "301" ] || [ "$CODE" = "302" ]; then
    pass "PyPI 可达"
  else
    fail "PyPI 不可达（HTTP $CODE）"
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
