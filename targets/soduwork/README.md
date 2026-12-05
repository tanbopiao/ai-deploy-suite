# SoduWork 私有化部署包

把 SoduWork（开源 AI 办公平台，MIT 许可证）装到你自己的服务器上：环境探测 → 克隆官方源码 → 官方四步安装（venv → 服务端依赖 → 管理页依赖 → 构建）→ 验收探测，全程日志留痕，可重跑（断点续装）。

## 环境要求

- Linux，Python >= 3.10，Node.js >= 18，git、curl
- 磁盘可用空间 >= 5GB
- 服务器可访问 PyPI 镜像与 npm registry
- 端口 18989 空闲（管理页默认端口，可用 `SODUWORK_PORT` 改）

## 使用步骤

```bash
# 1. 环境探测（只探测，不改环境）
bash precheck.sh

# 2. 一键部署（幂等，可重跑；口令经 stdin 直通，不落盘不进日志）
bash deploy.sh --password-stdin < 管理员口令文件
# 或交互式：bash deploy.sh

# 3. 验收探测
bash verify.sh
```

部署完成后浏览器打开 `http://<服务器IP>:18989`，用部署时设定的管理员口令登录，在「模型目录」接入你自持的大模型 API Key。

## 交付口径

- 本包不读取、不存储任何模型 API 密钥；密钥只存在于你的环境，由你在管理页自行接入。
- 安装日志在 `/tmp/soduwork-install.log`（不含口令）；部署台账 `~/soduwork-deploy-ledger.jsonl` 只增不覆盖。
- 断点续装：安装中断后重跑同一命令，已完成的步骤由官方启动器自动跳过，无需删数据重装。
- 回滚：停止 18989 端口进程，删除安装目录与 `~/.local/share/soduwork/` 数据目录即可。

## 合规说明

- SoduWork 采用 MIT 开源许可证，允许使用、修改、分发与商用；上游仓库 https://github.com/mdiri-ai/SoduWork 。
- 本部署包由独立技术团队提供，与 SoduWork 官方无隶属或合作关系。
- 交付物保留原软件版权与许可声明；不涉及任何闭源付费功能的绕过。

## 了解更多

- 官网主页：<https://www.huodouai.com>
- 产品服务（部署服务一览）：<https://www.huodouai.com/services.html>
- 工程案例：<https://www.huodouai.com/cases/>
