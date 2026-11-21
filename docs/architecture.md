# 架构说明

## 目标

让 agent 能在无人盯着的情况下完成小步改动，并让人用一条命令验收。

## 分层

1. **上下文**：`AGENTS.md`（短、命令优先）+ `docs/` + `specs/`
2. **验证**：`make check` = lint + typecheck + test，必须快、确定、可读
3. **反馈**：`make dev` / `make setup`；后续补 devcontainer
4. **边界**：`.claude/settings.json` 权限 + 检查脚本防呆
5. **变更**：小步提交、可回滚；一个 spec 对应一组测试
6. **知识**：ADR 记录"为什么"，spec 记录"做什么"

## 当前状态（MVP）

- 技术栈：未确定（`scripts/check.sh` 会按 `package.json` / `pyproject.toml` / `go.mod` / `Cargo.toml` 自动识别）
- 测试：无（确定技术栈后，先给第一条验收标准写测试）
- CI：GitHub Actions 跑 `make doctor && make check`

## 约束

- `make check` 必须在 60 秒内跑完；超过就拆分或加缓存。
- 测试必须确定性：固定时间、固定随机种子、隔离外部依赖。
- 不提交 `.env`、密钥、构建产物。
- 一个变更只做一件事，保证可单独回滚。

## 演进触发条件

| 现象 | 下一步 |
|---|---|
| 同一个约定被反复口头解释 | 写进 `AGENTS.md`，或做成 skill |
| 改完不敢提交 | 补关键路径测试；考虑 diff 范围的 mutation testing |
| spec 和代码开始脱节 | 把验收标准迁进测试，删掉重复描述 |
| 单次任务经常超过一个上下文窗口 | 拆 spec；接 OpenSpec 等轻量 spec 工具 |
| 多人协作、需要审计 | 加 CI 强制门禁、PR 模板、CODEOWNERS |
