#!/usr/bin/env bash
# deploy.sh — SoduWork 标准部署 v1.0（基于 2026-11-17 真实环境四步实测流程固化）
#
# 用法:
#   ./deploy.sh --password-stdin < 管理员口令        # 非交互（推荐，口令不经参数不留痕）
#   ./deploy.sh                                     # 交互式（在终端内输入口令）
# 选项:
#   --repo URL      仓库地址（默认 https://github.com/mdiri-ai/SoduWork）
#   --dir PATH      安装目录（默认 ~/soduwork）
#   --port PORT     管理页端口（默认 18989，写入环境变量 SODUWORK_PORT 供启动器识别）
#   --skip-clone    目录已存在时跳过克隆（断点续装）
#
# 纪律: 口令仅经 stdin 传入启动器，不写入任何文件与日志；全步输出带时间戳；
#       已完成步骤由官方启动器自动跳过（幂等，中断后重跑即可续装）。
set -uo pipefail

REPO="https://github.com/mdiri-ai/SoduWork"
DIR="$HOME/soduwork"
PORT="${SODUWORK_PORT:-18989}"
PASSWORD_STDIN=0
SKIP_CLONE=0

while [ $# -gt 0 ]; do
  case "$1" in
    --repo)      REPO="$2"; shift 2;;
    --dir)       DIR="$2"; shift 2;;
    --port)      PORT="$2"; shift 2;;
    --password-stdin) PASSWORD_STDIN=1; shift;;
    --skip-clone) SKIP_CLONE=1; shift;;
    *) echo "未知参数: $1" >&2; exit 64;;
  esac
done

ts() { date '+%Y-%m-%dT%H:%M:%S%z'; }
log() { printf '[%s] %s\n' "$(ts)" "$*"; }

# 步骤 0：环境探测
log "[0/5] 环境探测"
"$(dirname "$0")/precheck.sh" || { log "环境探测未通过，停止"; exit 1; }

# 步骤 1：获取源码
# 实战验证记录对应 2026-12-05 主干 commit 405c26c；可用 SODUWORK_REF 指定分支/标签/提交
if [ -d "$DIR/.git" ] || [ "$SKIP_CLONE" -eq 1 ]; then
  log "[1/5] 源码已存在（$DIR），跳过克隆（断点续装）"
else
  log "[1/5] 克隆 $REPO -> $DIR"
  git clone --depth 1 "$REPO" "$DIR" || { log "克隆失败"; exit 1; }
fi
if [ -n "${SODUWORK_REF:-}" ] && [ -d "$DIR/.git" ]; then
  log "[1/5] 切换到指定版本 $SODUWORK_REF"
  git -C "$DIR" fetch --depth 1 origin "$SODUWORK_REF" && git -C "$DIR" checkout FETCH_HEAD || { log "版本切换失败"; exit 1; }
fi
if [ -d "$DIR/.git" ]; then
  log "[1/5] 当前源码版本: $(git -C "$DIR" rev-parse --short HEAD 2>/dev/null || echo '未知')"
fi

# 步骤 2-4：官方四步启动（venv -> 服务端依赖 -> 管理页依赖 -> 构建）
# 启动器幂等：已完成步骤自动跳过；中断后重跑同一命令即续装。
cd "$DIR" || exit 1
export SODUWORK_PORT="$PORT"
log "[2/5] 启动官方四步安装（端口 $PORT；已完成步骤将自动跳过）"

if [ "$PASSWORD_STDIN" -eq 1 ]; then
  # 口令经 stdin 直通启动器，不落盘、不进日志；启动器后台运行，本脚本继续验收
  nohup python3 start.py --password-stdin > /tmp/soduwork-install.log 2>&1 &
else
  nohup python3 start.py > /tmp/soduwork-install.log 2>&1 &
fi
STARTER_PID=$!
log "    启动器后台运行（PID $STARTER_PID），等待管理页就绪（首次安装约 2-4 分钟）"

READY=0
for _ in $(seq 1 60); do
  HTTP=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}" 2>/dev/null || echo 000)
  [ "$HTTP" = "200" ] && { READY=1; break; }
  kill -0 "$STARTER_PID" 2>/dev/null || break
  sleep 10
done
tail -5 /tmp/soduwork-install.log | sed 's/^/  /'
if [ "$READY" -ne 1 ]; then
  log "管理页未就绪，详见 /tmp/soduwork-install.log（日志不含口令）"
  exit 1
fi
log "[3/5] 四步安装完成，服务已后台运行，数据库迁移由启动器自动执行"

# 步骤 5：验收探测
log "[4/5] 验收探测"
sleep 3
HTTP=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}" 2>/dev/null || echo 000)
if [ "$HTTP" = "200" ]; then
  log "[5/5] 管理页 http://127.0.0.1:${PORT} 返回 200 —— 部署完成"
else
  log "管理页返回 $HTTP（非 200）。启动可能仍在后台进行，60 秒后重试一次"
  sleep 60
  HTTP=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}" 2>/dev/null || echo 000)
  [ "$HTTP" = "200" ] && log "[5/5] 复测 200 —— 部署完成" || { log "复测仍为 $HTTP，转人工排查（日志: $DIR 数据目录 startup.log）"; exit 1; }
fi

# 台账（只增不覆盖；不含口令）
LEDGER="$HOME/soduwork-deploy-ledger.jsonl"
printf '{"ts":"%s","event":"soduwork_deploy_ok","dir":"%s","port":"%s","http":"%s"}\n' \
  "$(ts)" "$DIR" "$PORT" "$HTTP" >> "$LEDGER"
log "台账已记: $LEDGER"
log "下一步: 登录管理页 -> 能力配置 -> 模型目录，接入您自持的大模型密钥（密钥由您自持，我方不经手不入档）"
