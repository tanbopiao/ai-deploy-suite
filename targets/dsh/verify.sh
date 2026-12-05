#!/usr/bin/env bash
# DSH (DeepSeek Harness) 私有化部署 - 验收探测
# 用法: bash verify.sh
set -u
FAIL=0
pass() { echo "[PASS] $1"; }
fail() { echo "[FAIL] $1"; FAIL=1; }

echo "== DSH 验收探测 $(date -u '+%Y-%m-%d %H:%M UTC') =="

# A. 环境安装
if command -v dsh >/dev/null 2>&1; then
  pass "A1 dsh 命令可用 ($(dsh --version 2>/dev/null || echo '版本未知'))"
else
  fail "A1 dsh 命令不可用"
fi

# B. 服务可用
if command -v curl >/dev/null 2>&1; then
  CODE=$(curl -s -o /dev/null -m 5 -w '%{http_code}' http://127.0.0.1:3080/ 2>/dev/null)
  if [ "$CODE" = "200" ]; then
    pass "B1 Web UI 本机可达 (http://127.0.0.1:3080 → 200)"
  elif [ "$CODE" = "401" ]; then
    pass "B1 Web UI 本机可达 (401 = 令牌访问保护已启用，属正常；带 token 地址见 dsh-web.log)"
  else
    fail "B1 Web UI 未就绪 (HTTP ${CODE:-无响应})，可查看 dsh-web.log"
  fi
  if command -v ss >/dev/null 2>&1 && ss -ltn 2>/dev/null | grep -q ':3080 '; then
    pass "B2 端口 3080 监听中"
  elif [ "$CODE" = "200" ] || [ "$CODE" = "401" ]; then
    pass "B2 端口 3080 监听中（本机无 ss/netstat 权限，以 HTTP 探测为准）"
  else
    fail "B2 端口 3080 未监听"
  fi
else
  fail "B 组探测缺少 curl"
fi

# C. 模型接入（人工确认项，不做密钥探测）
echo "[INFO] C 模型接入: 请在 Web UI Settings 中确认已配置您自持的 API Key 并完成一次对话测试（本脚本不接触密钥）"

# D. 交付物
if [ -f "$(dirname "$0")/deploy-log.txt" ]; then
  pass "D1 部署日志在位 ($(dirname "$0")/deploy-log.txt)"
else
  fail "D1 部署日志缺失"
fi

echo "== 验收结束 =="
if [ "$FAIL" -eq 0 ]; then
  echo "结论: 验收通过（C 项为人工确认项）"
else
  echo "结论: 存在未通过项，全绿才出验收回执"
fi
exit $FAIL
