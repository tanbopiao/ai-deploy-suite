#!/usr/bin/env bash
# openJiuwen（九问）私有化部署 - 主流程
# 用法: bash deploy.sh
# 特性: 幂等可重跑（断点续装）；全程日志留痕；不接触任何 API 密钥。
set -u -o pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
LOG="$DIR/deploy-log.txt"
log() { echo "[$(date -u '+%Y-%m-%d %H:%M:%S UTC')] $*" | tee -a "$LOG"; }

log "== openJiuwen 部署开始 =="

# 0. 先探测
log "步骤 0/4 环境探测"
if ! bash "$DIR/precheck.sh" | tee -a "$LOG"; then
  log "环境探测未通过，中止。请处理后重跑本脚本（已装步骤会自动跳过）。"
  exit 1
fi

# 1. 安装 SDK（幂等）
# 默认固定到实战验证过的版本（2026-12-20 干净环境端到端复跑记录）；可用 JIUWEN_VERSION 环境变量覆盖
JIUWEN_VERSION="${JIUWEN_VERSION:-0.1.23}"
log "步骤 1/4 安装 openjiuwen（pip，固定版本 ${JIUWEN_VERSION}）"
if python3 -c "import openjiuwen" >/dev/null 2>&1; then
  log "已检测到 openjiuwen $(python3 -m pip show openjiuwen 2>/dev/null | awk '/^Version/{print $2}')，跳过安装"
else
  # 当前 Python 缺 pip 时先自动补装
  if ! python3 -m pip --version >/dev/null 2>&1; then
    log "当前 Python 缺 pip，尝试 ensurepip 补装"
    python3 -m ensurepip --upgrade >> "$LOG" 2>&1 || { log "ensurepip 补装失败，详见 $LOG"; exit 1; }
  fi
  python3 -m pip install "openjiuwen==${JIUWEN_VERSION}" >> "$LOG" 2>&1 || { log "pip 安装失败，详见 $LOG"; exit 1; }
  log "安装完成: openjiuwen $(python3 -m pip show openjiuwen 2>/dev/null | awk '/^Version/{print $2}')"
fi

# 2. 最小连通验证
log "步骤 2/4 SDK 导入验证"
python3 -c "import openjiuwen; print('openjiuwen import OK')" | tee -a "$LOG" || { log "SDK 导入失败，详见 $LOG"; exit 1; }

# 3. 模型接入引导（密钥客户自持，本脚本不接触）
log "步骤 3/4 模型接入（人工步骤，见 README）"
log "提示: 在你的代码中用 ModelConfig 填入你自持的模型端点与 API Key（OpenAI 兼容接口均可，示例见 README）。本脚本不读取、不存储任何密钥。"

# 4. 验收
log "步骤 4/4 验收探测"
if bash "$DIR/verify.sh" | tee -a "$LOG"; then
  log "== 部署完成，验收通过 =="
else
  log "== 部署完成，但验收存在未通过项，请查看上方输出 =="
  exit 1
fi
