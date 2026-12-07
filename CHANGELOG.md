# Changelog

All notable changes to this project will be documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-06

### Changed
- Deploy scripts now pin the field-tested upstream versions by default
  (DSH `0.2.2-rc.5`, openjiuwen `0.1.22`; SoduWork supports `SODUWORK_REF`
  and logs the cloned commit). Override via environment variables.

### Added
- "Proven in the field" sections (Chinese and English) with pinned versions
  and a 2026-12-06 freshness recheck note; English README
  (`README.en-US.md`).

## [0.2.0] - 2026-12-05

### Added
- SoduWork target: precheck / deploy / verify kit, wired into
  `experience.sh`; README and NOTICE updated.

## [0.1.0] - 2026-12-05

### Added
- One-command experience flow: official upstream install + enhancement layer
  (post-deploy guardian, read-only security baseline, model gateway demo,
  scenario template sample) for DSH, Jiuwen Swarm and SoduWork.
