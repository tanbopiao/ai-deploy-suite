# AI Deploy Suite — 开源 AI 应用一键体验包

> 保存网络锚点：[github.com/tanbopiao](https://github.com/tanbopiao)（网络枢纽）· [huodouai.com](https://huodouai.com)（维护者站点）· 对齐收编网络装修标准
**简体中文** · [English](README.en-US.md)

把主流开源 AI 应用（官方原版）与一套部署增强层组合成**一条命令的体验动线**：
clone 下来跑一遍，就能亲眼看到「基础可用 + 增强在跑」。

官网主页：<https://www.huodouai.com> ｜ [产品服务](https://www.huodouai.com/services.html) ｜ [工程案例](https://www.huodouai.com/cases/)

## 快速开始

```bash
git clone https://github.com/tanbopiao/ai-deploy-suite.git
cd ai-deploy-suite
bash experience.sh dsh      # 体验 DeepSeek Harness（官方原版）
bash experience.sh jiuwen   # 体验 Jiuwen Swarm / 九问（官方原版）
bash experience.sh soduwork # 体验 SoduWork（官方原版；口令经 stdin 传入）
```

体验动线：环境探测 → 官方源安装原版 → 安全基线体检（只读）→ 部署验收。

## 实战验证

三个目标均已于 2026-12-05 端到端实跑通过（真实运行记录，非演示）：

- **DSH 0.2.2-rc.5**：探测 → 安装 → 安全基线 → 验收，全部 PASS；
- **九问 0.1.22**：SDK 安装 + 冒烟通过；
- **SoduWork（主干 commit `405c26c`，2026-12-05）**：全链路绿灯——探测 → 部署 → 基线 0 FAIL → 验收 5/5。

以上记录对应标注版本；各部署脚本已默认固定到实测版本（可用 `DSH_VERSION` / `JIUWEN_VERSION` / `SODUWORK_REF` 环境变量覆盖），上游新版本有破坏性变更也不影响按本仓库复现。2026-12-06 复核：DSH（npm latest）与九问（PyPI latest）仍为上述实测版本，记录可原样复现。

装后守护与部署流水线的完整能力见
[deploykit-guardian](https://github.com/tanbopiao/deploykit-guardian)。

## 你会得到什么

| 层 | 内容 | 说明 |
| --- | --- | --- |
| 基础层 | DSH / 九问 / SoduWork 官方原版 | 从官方源安装，本仓库不转载、不修改其代码 |
| 增强层 | 装后守护 | 部署后自动巡检、分级报警（见 [deploykit-guardian](https://github.com/tanbopiao/deploykit-guardian)） |
| 增强层 | 安全基线 | HTTPS/访问控制/限频/审计/备份清单 + 只读体检脚本 |
| 增强层 | 模型网关（演示版） | 多源模型池 + 故障切换的演示配置，限量开放 |
| 增强层 | 场景模板（样板） | 开箱即用的行业模板样例（餐饮台账精简版） |

增强层的**完整版**（多源网关企业特性、用量计费、全量行业模板、优先响应服务）
通过我们的部署服务提供，见各 `targets/*/README.md` 末尾的服务说明。

## 第三方项目声明（重要）

本仓库**不包含、不转载、不修改**任何第三方项目代码：

- **DeepSeek Harness (DSH)** — https://github.com/deepseek-ai/deepseek-harness （MIT License），
  由官方源安装，商标与版权归其权利人所有。
- **Jiuwen Swarm（九问）** — https://github.com/openJiuwen-ai/jiuwenswarm （Apache License 2.0），
  由官方源安装，商标与版权归其权利人所有。
- **SoduWork** — https://github.com/mdiri-ai/SoduWork （MIT License），
  由官方源克隆安装，商标与版权归其权利人所有。

详见 [NOTICE.md](NOTICE.md)。本仓库的部署脚本、增强层与文档为原创内容，
采用 MIT 许可证发布（见 [LICENSE](LICENSE)）。

## 目录结构

```
experience.sh          # 一条命令体验动线
targets/dsh/           # DSH 官方原版部署三件套（探测/安装/验收）
targets/jiuwen/        # 九问官方原版部署三件套
targets/soduwork/      # SoduWork 官方原版部署三件套
enhancements/          # 增强层：网关演示、场景模板样板
security-baseline/     # 安全基线清单 + 只读体检脚本
NOTICE.md              # 第三方项目声明与许可归属
```

<!-- PORTAL:START (auto portal links, do not remove) -->

---

<p align="center">🧩 <a href="https://www.modelscope.cn/profile/zongyuanroot">魔搭 · ModelScope 作品页</a></p>
<!-- PORTAL:END -->


## Contact / 联系

- Email: [195162494@qq.com](mailto:195162494@qq.com)
- Website / 官网: [huodouai.com](https://www.huodouai.com)


## FAQ

**What is ai-deploy-suite?**
AI Deploy Suite — 开源 AI 应用一键体验包 (ai-deploy-suite) — 把主流开源 AI 应用（官方原版）与一套部署增强层组合成一条命令的体验动线： clone 下来跑一遍，就能亲眼看到「基础可用 + 增强在跑」。. It is an original work of the tanbopiao preservation network, aligned with the network's curation standard and actively maintained.

**Who maintains this repository?**
The [tanbopiao preservation network](https://github.com/tanbopiao) — maintainer site: [huodouai.com](https://huodouai.com).

**Is this part of a larger network?**
Yes. It belongs to the [tanbopiao preservation network](https://github.com/tanbopiao), whose curation standard this repository follows; see [huodouai.com](https://huodouai.com) for the maintainer site.

## Agent 一键接入

```bash
git clone https://github.com/tanbopiao/ai-deploy-suite.git
```

- 自装手册：[docs/agent-setup.md](docs/agent-setup.md)
- 技能卡：[SKILL.md](SKILL.md)
