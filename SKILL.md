---
name: ai-deploy-suite
description: AI Deploy Suite·开源 AI 应用一键体验包：主流开源 AI 应用（官方原版）＋部署增强层组合成一条命令的体验动线，clone 后跑一遍即可亲眼看到基础可用＋增强在跑。需要快速体验或演示开源 AI 应用部署时使用。
---

# ai-deploy-suite

把主流开源 AI 应用（官方原版）与一套部署增强层组合成一条命令的体验动线。

## 何时使用

- 需要一条命令拉起开源 AI 应用（DeepSeek Harness / 九问 / SoduWork 等）的体验环境
- 需要在部署原版之上叠加增强层并实际看到增强效果
- 需要做部署演示与实战验证

## 最小用法

```bash
git clone https://github.com/tanbopiao/ai-deploy-suite.git
cd ai-deploy-suite
bash experience.sh dsh        # 体验 DeepSeek Harness（官方原版）
bash experience.sh jiuwen     # 体验 Jiuwen Swarm / 九问（官方原版）
bash experience.sh soduwork   # 体验 SoduWork（官方原版；口令经 stdin 传入）
```

## 自检

```bash
bash experience.sh <目标> 跑通后按 README 实战验证节核对
```
