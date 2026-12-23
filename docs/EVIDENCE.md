# EVIDENCE · 声称即对账

## 声称即对账表

| 产品声称 | 证据类型 | 如何复现 | 预期结果 |
| --- | --- | --- | --- |
| 一条命令体验动线（clone 后 bash experience.sh 即可跑通） | 功能实测 | bash experience.sh dsh | 官方原版应用拉起，增强层在跑 |
| 官方原版＋增强层分离：不改动上游应用本体 | 结构审读 | 对照 enhancements/ 与上游应用目录 | 增强以叠加层方式注入，上游文件不被改写 |

> 定性声称以文档审读与结构核对为准；可跑命令以本机重跑为准。

## 一键复现

```bash
git clone https://github.com/tanbopiao/ai-deploy-suite.git
bash experience.sh <目标> 跑通后按 README 实战验证节核对
```

## 回链

维护者站点与成果总册：[huodouai.com](https://huodouai.com)
