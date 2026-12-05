# DSH (DeepSeek Harness) 私有化部署包

把 DeepSeek Harness（开源 AI Agent 运行框架，MIT 许可证）装到你自己的服务器上：环境探测 → 自动安装 → 启动 Web UI → 验收探测，全程日志留痕，可重跑（断点续装）。

## 环境要求

- Linux（macOS 亦可），Node.js >= 20（建议 20 LTS）+ npm
- 磁盘可用空间 >= 2GB
- 服务器可访问 npm registry
- 端口 3080 空闲（DSH Web UI 默认端口）

## 使用步骤

```bash
# 1. 环境探测（只探测，不改环境）
bash precheck.sh

# 2. 一键部署（幂等，可重跑）
bash deploy.sh

# 3. 验收探测
bash verify.sh
```

部署完成后浏览器打开 `http://<服务器IP>:3080`，在 Settings 中填入你自持的模型 API Key（DeepSeek 官方 API 或任何 OpenAI 兼容端点）。

## 交付口径

- 本包不读取、不存储任何 API 密钥；密钥只存在于你的环境。
- `deploy-log.txt` 为部署日志，`dsh-web.log` 为服务运行日志，均留在本目录。
- 回滚：`npm uninstall -g @deepseek-ai/dsh`，并停掉 3080 端口进程即可。

## 合规说明

- DeepSeek Harness 采用 MIT 开源许可证，允许使用、修改与商用。
- 本部署包由独立技术团队提供，与 DeepSeek 官方无隶属或合作关系。
- 交付物保留原软件版权与许可声明；不涉及任何闭源付费功能的绕过。

## 了解更多

- 官网主页：<https://www.huodouai.com>
- 产品服务（部署服务一览）：<https://www.huodouai.com/services.html>
- 工程案例：<https://www.huodouai.com/cases/>
