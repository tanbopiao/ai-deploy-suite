# openJiuwen（九问）私有化部署包

把 openJiuwen（开源生产级 AI Agent 平台，Apache-2.0 许可证）装到你自己的服务器上：环境探测 → 自动安装 → SDK 冒烟 → 验收探测，全程日志留痕，可重跑（断点续装）。

## 环境要求

- Linux（macOS 亦可），Python 3.11–3.13 + pip
- 磁盘可用空间 >= 5GB
- 服务器可访问 PyPI
- Docker（可选）：部署完整平台（Agent Studio 可视化编排台）时需要

## 使用步骤

```bash
# 1. 环境探测（只探测，不改环境）
bash precheck.sh

# 2. 一键部署（幂等，可重跑）
bash deploy.sh

# 3. 验收探测
bash verify.sh
```

部署完成后，在你的代码中接入自持的模型端点（Qwen / DeepSeek / GLM / Ollama 本地模型等 OpenAI 兼容接口均可）：

```python
from openjiuwen.core.foundation.llm import ModelConfig

llm_cfg = ModelConfig(
    model_provider="openai_compatible",
    model_info={
        "model": "<模型名>",
        "api_key": "<你自持的 Key>",
        "api_base": "http://<你的模型端点>/v1",
    },
)
```

## 两种部署形态

- **SDK 方式**（本包默认）：`pip install openjiuwen`，在业务代码里构建 Agent / Workflow。
- **完整平台方式**（可选）：用 Docker 拉起全套 Web 服务，浏览器打开 Agent Studio 拖拽编排；需要另行规划，可在服务沟通时提出。

## 交付口径

- 本包不读取、不存储任何 API 密钥；密钥只存在于你的环境。
- `deploy-log.txt` 为部署日志，留在本目录。
- 回滚：`pip uninstall openjiuwen` 即可；Docker 形态按 compose 文件停删容器。

## 合规说明

- openJiuwen 采用 Apache-2.0 开源许可证，允许使用、修改与商用。
- 本部署包由独立技术团队提供，与 openJiuwen 社区及华为无隶属或合作关系。
- 交付物保留原软件版权与许可声明；不涉及任何闭源付费功能的绕过。

## 了解更多

- 官网主页：<https://www.huodouai.com>
- 产品服务（部署服务一览）：<https://www.huodouai.com/services.html>
- 工程案例：<https://www.huodouai.com/cases/>
