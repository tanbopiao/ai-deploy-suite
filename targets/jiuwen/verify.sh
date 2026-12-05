#!/usr/bin/env bash
# openJiuwen（九问）私有化部署 - 验收探测
# 用法: bash verify.sh
set -u
FAIL=0
pass() { echo "[PASS] $1"; }
fail() { echo "[FAIL] $1"; FAIL=1; }

echo "== openJiuwen 验收探测 $(date -u '+%Y-%m-%d %H:%M UTC') =="

# A. 环境安装
if python3 -c "import openjiuwen" >/dev/null 2>&1; then
  pass "A1 openjiuwen SDK 导入正常 ($(python3 -m pip show openjiuwen 2>/dev/null | awk '/^Version/{print $2}'))"
else
  fail "A1 openjiuwen SDK 不可用"
fi

# B. 最小可运行（模型配置构造冒烟，不调外部模型）
if python3 - <<'EOF' >/dev/null 2>&1
from openjiuwen.core.foundation.llm import ModelConfig
cfg = ModelConfig(model_provider="openai_compatible", model_info={"model": "smoke", "api_key": "dummy", "api_base": "http://127.0.0.1:1/v1"})
print(type(cfg).__name__)
EOF
then
  pass "B1 ModelConfig 构造冒烟通过（不发起真实模型调用）"
else
  fail "B1 ModelConfig 构造失败"
fi

# C. 模型接入（人工确认项，不做密钥探测）
echo "[INFO] C 模型接入: 请按 README 用你自持的 API Key 完成一次真实对话测试（本脚本不接触密钥）"

# D. 交付物
if [ -f "$(dirname "$0")/deploy-log.txt" ]; then
  pass "D1 部署日志在位 ($(dirname "$0")/deploy-log.txt)"
else
  fail "D1 部署日志缺失"
fi

echo "== 验收结束 =="
if [ "$FAIL" -eq 0 ]; then
  echo "结论: 验收通过（C 项为人工确认项；完整平台 Agent Studio 部署见 README Docker 路径）"
else
  echo "结论: 存在未通过项，全绿才出验收回执"
fi
exit $FAIL
