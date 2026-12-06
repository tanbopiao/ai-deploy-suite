#!/usr/bin/env bash
# DSH (DeepSeek Harness) 私有化部署 - 主流程
# 用法: bash deploy.sh
# 特性: 幂等可重跑（断点续装）；全程日志留痕；不接触任何 API 密钥。
set -u -o pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
LOG="$DIR/deploy-log.txt"
log() { echo "[$(date -u '+%Y-%m-%d %H:%M:%S UTC')] $*" | tee -a "$LOG"; }

log "== DSH 部署开始 =="

# 0. 先探测
log "步骤 0/4 环境探测"
if ! bash "$DIR/precheck.sh" | tee -a "$LOG"; then
  log "环境探测未通过，中止。请处理后重跑本脚本（已装步骤会自动跳过）。"
  exit 1
fi

# 1. 安装 DSH（幂等）
# 默认固定到实战验证过的版本（2026-12-05 端到端实跑记录）；可用 DSH_VERSION 环境变量覆盖
DSH_VERSION="${DSH_VERSION:-0.2.2-rc.5}"
log "步骤 1/4 安装 DeepSeek Harness（npm 全局，固定版本 ${DSH_VERSION}）"
if command -v dsh >/dev/null 2>&1; then
  log "已检测到 dsh $(dsh --version 2>/dev/null || echo '未知版本')，跳过安装"
else
  # 优先官方源 + 显式版本号（DSH 最新版为预发布号，裸装 @dsh 会因 semver 预发布排除规则报 notarget）
  if ! npm install -g "@deepseek-ai/dsh@${DSH_VERSION}" --registry=https://registry.npmjs.org/ >> "$LOG" 2>&1; then
    log "官方源安装未成功，回退默认源重试"
    npm install -g "@deepseek-ai/dsh@${DSH_VERSION}" >> "$LOG" 2>&1 || { log "npm 安装失败，详见 $LOG"; exit 1; }
  fi
  log "安装完成: dsh $(dsh --version 2>/dev/null || echo '已安装')"
fi

# 2. 启动 Web UI（幂等）
log "步骤 2/4 启动 Web UI（端口 3080）"
if curl -s -o /dev/null -m 3 http://127.0.0.1:3080/ 2>/dev/null; then
  log "端口 3080 已有服务在跑，跳过启动"
else
  nohup dsh web --no-open >> "$DIR/dsh-web.log" 2>&1 &
  log "启动命令已发出，等待服务就绪"
  for i in $(seq 1 30); do
    if curl -s -o /dev/null -m 2 http://127.0.0.1:3080/ 2>/dev/null; then break; fi
    sleep 2
  done
fi

# 3. 模型接入引导（密钥客户自持，本脚本不接触）
log "步骤 3/4 模型接入（人工步骤，见 README）"
log "提示: 打开 http://<服务器IP>:3080 → Settings → 填入您自己的模型 API Key。本脚本不读取、不存储任何密钥。"

# 4. 验收
log "步骤 4/4 验收探测"
if bash "$DIR/verify.sh" | tee -a "$LOG"; then
  log "== 部署完成，验收通过 =="
else
  log "== 部署完成，但验收存在未通过项，请查看上方输出 =="
  exit 1
fi
