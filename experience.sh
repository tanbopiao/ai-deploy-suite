#!/usr/bin/env bash
# AI Deploy Suite — 一条命令体验：官方原版安装 + 增强层叠加
# 用法: bash experience.sh <dsh|jiuwen|soduwork>
set -u -o pipefail

TARGET="${1:-}"
if [ "$TARGET" != "dsh" ] && [ "$TARGET" != "jiuwen" ] && [ "$TARGET" != "soduwork" ]; then
  echo "用法: bash experience.sh <dsh|jiuwen|soduwork>"
  echo "  dsh      = DeepSeek Harness（官方原版安装）"
  echo "  jiuwen   = Jiuwen Swarm / 九问（官方原版安装）"
  echo "  soduwork = SoduWork（官方原版安装；管理员口令经 stdin 传入，"
  echo "             如: printf '你的口令\\n' | bash experience.sh soduwork）"
  exit 1
fi

echo "=============================================="
echo " AI Deploy Suite 体验动线 — 目标: $TARGET"
echo " 第三方项目均从官方源安装，本仓库不转载其代码"
echo "=============================================="

echo
echo "[1/4] 环境探测（只探测，不改环境）"
bash "targets/${TARGET}/precheck.sh" || { echo "环境探测未通过，已停止。"; exit 1; }

echo
echo "[2/4] 安装官方原版 $TARGET"
bash "targets/${TARGET}/deploy.sh" || { echo "安装未完成，请查看上方日志。"; exit 1; }

echo
echo "[3/4] 安全基线体检（只读）"
bash security-baseline/baseline-check.sh || true

echo
echo "[4/4] 部署验收"
bash "targets/${TARGET}/verify.sh" || { echo "验收未通过，请查看上方日志。"; exit 1; }

echo
echo "=============================================="
echo " 体验动线完成！"
echo " 基础层: $TARGET 官方原版已就绪"
echo " 增强层: 守护/安全基线/网关演示/场景模板见 enhancements/"
echo " 完整增强版（多源网关/计费/行业模板）见 README 服务说明"
echo "=============================================="
