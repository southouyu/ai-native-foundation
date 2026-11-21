# 架构说明

## 目标

让 agent 能在无人盯着的情况下完成小步改动，并让人用一条命令验收。

## 分层

1. **上下文**：`AGENTS.md`（短、命令优先）+ `docs/` + `specs/`
2. **验证**：`make check` = lint + typecheck + test，必须快、确定、可读；地基自身由 `make selftest` 验证
3. **反馈**：`make dev` / `make setup`；后续补 devcontainer
4. **边界**：`.claude/settings.json` 权限 + 检查脚本防呆
5. **变更**：小步提交、可回滚；一个 spec 对应一组测试
6. **知识**：ADR 记录"为什么"，spec 记录"做什么"

## 当前状态（MVP）

- 技术栈：未确定（`scripts/check.sh` 会按 `package.json` / `pyproject.toml` / `go.mod` / `Cargo.toml` 自动识别）
- 测试：无（确定技术栈后，先给第一条验收标准写测试）
- 地基自测：`tests/foundation/selftest.sh`（`make selftest`）
- CI：GitHub Actions 跑 `make doctor && make setup && make check && make selftest`

## 约束

- `make check` 必须在 60 秒内跑完；超过就拆分或加缓存。
- 测试必须确定性：固定时间、固定随机种子、隔离外部依赖。
- 不提交 `.env`、密钥、构建产物。
- 一个变更只做一件事，保证可单独回滚。

## 演进触发条件

完整清单、验收标准与摩擦日志见 `docs/roadmap.md`。

核心原则：只在真实项目出现可观察触发条件时增加复杂度，一次只加一根支柱；
没有触发器的能力先记录，不预先实现。
