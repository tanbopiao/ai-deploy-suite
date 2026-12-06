# AI Deploy Suite — One-Command Experience Pack for Open-Source AI Apps

[简体中文](README.md) · **English**

This repo bundles mainstream open-source AI apps (official upstream versions)
with a deployment enhancement layer into a **one-command experience flow**:
clone it, run it once, and see for yourself — "the base app works, and the
enhancements are running."

Homepage: <https://www.huodouai.com> ｜ [Services](https://www.huodouai.com/services.html) ｜ [Engineering cases](https://www.huodouai.com/cases/)

## Quick start

```bash
git clone https://github.com/tanbopiao/ai-deploy-suite.git
cd ai-deploy-suite
bash experience.sh dsh      # try DeepSeek Harness (official upstream)
bash experience.sh jiuwen   # try Jiuwen Swarm (official upstream)
bash experience.sh soduwork # try SoduWork (official upstream; password via stdin)
```

The flow: environment precheck → install official upstream → security
baseline check (read-only) → deployment acceptance.

## Proven in the field

All three targets were run end-to-end on 2026-12-05 (real runs, not
simulations):

- **DSH 0.2.2-rc.5**: precheck → install → security baseline → acceptance, all PASS;
- **Jiuwen Swarm 0.1.22**: SDK install + smoke check passed;
- **SoduWork (mainline commit `405c26c`, 2026-12-05)**: full pipeline green — precheck → deploy → baseline 0 FAIL → acceptance 5/5.

These records correspond to the pinned versions above; the deploy scripts
default to the tested versions (overridable via the `DSH_VERSION` /
`JIUWEN_VERSION` / `SODUWORK_REF` environment variables), so breaking changes
in newer upstream releases do not affect reproduction from this repo.
Re-checked on 2026-12-06: DSH (npm latest) and Jiuwen Swarm (PyPI latest) are
still at the tested versions, so the records remain reproducible as-is.

The full post-deploy guardian and deploy pipeline live in
[deploykit-guardian](https://github.com/tanbopiao/deploykit-guardian).

## What you get

| Layer | Content | Notes |
| --- | --- | --- |
| Base layer | Official upstream DSH / Jiuwen Swarm / SoduWork | Installed from official sources; this repo does not rehost or modify their code |
| Enhancement | Post-deploy guardian | Automated patrol and graded alerting after deploy (see [deploykit-guardian](https://github.com/tanbopiao/deploykit-guardian)) |
| Enhancement | Security baseline | HTTPS / access control / rate limiting / audit / backup checklist + read-only check script |
| Enhancement | Model gateway (demo) | Demo configuration of a multi-source model pool with failover, limited availability |
| Enhancement | Scenario templates (samples) | Out-of-the-box industry template samples (slim restaurant ledger) |

The **full** enhancement layer (multi-source gateway enterprise features,
usage metering, the complete industry template set, priority support) is
available through our deployment services — see the service notes at the end
of each `targets/*/README.md`.

## Third-party project notices (important)

This repository **does not contain, rehost, or modify** any third-party
project code:

- **DeepSeek Harness (DSH)** — https://github.com/deepseek-ai/deepseek-harness (MIT License),
  installed from the official source; trademarks and copyright belong to their respective owners.
- **Jiuwen Swarm** — https://github.com/openJiuwen-ai/jiuwenswarm (Apache License 2.0),
  installed from the official source; trademarks and copyright belong to their respective owners.
- **SoduWork** — https://github.com/mdiri-ai/SoduWork (MIT License),
  cloned and installed from the official source; trademarks and copyright belong to their respective owners.

See [NOTICE.md](NOTICE.md). The deploy scripts, enhancement layer, and
documentation in this repository are original work, released under the MIT
License (see [LICENSE](LICENSE)).

## Repository layout

```
experience.sh          # one-command experience flow
targets/dsh/           # DSH official-upstream deploy kit (precheck/deploy/verify)
targets/jiuwen/        # Jiuwen Swarm official-upstream deploy kit
targets/soduwork/      # SoduWork official-upstream deploy kit
enhancements/          # enhancement layer: gateway demo, scenario template samples
security-baseline/     # security baseline checklist + read-only check script
NOTICE.md              # third-party project notices and license attribution
```
