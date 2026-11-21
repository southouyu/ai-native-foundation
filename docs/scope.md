# 适用范围与非目标

## 适用

- 单人 / 小团队，git 仓库，单 package
- macOS / Linux（bash + GNU/BSD 常见工具）
- 新项目，或想给已有项目加一层验证回路

## 不适用

- monorepo（多 package 检测矩阵）
- Windows 原生 shell（建议 WSL）
- 多 agent 编排、LLM 行为评测
- 生产部署、密钥管理、合规审计

## 承诺

骨架只保证「改动可验证、可回滚」，不替你做产品判断。
所有检查的最终解释权在项目自己：`make check` 只是信号，不是真理。

## 验证方式

用一个真实小项目连续使用两周，再决定是否升级。升级条件见 `docs/roadmap.md`。
