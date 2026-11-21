@AGENTS.md

# Claude Code 补充

- `@AGENTS.md` 是唯一事实来源；规则冲突时以它为准。
- 多步任务先用 plan mode 给出计划，确认后再写代码。
- 改完必须运行 `make check`；只跑单个测试不能算完成。
- 改动 `scripts/`、`Makefile` 或 `.claude/` 时，必须再运行 `make selftest`。
- 新功能先在 `specs/` 建文件（模板 `specs/_template.md`），再写测试，最后实现。
- 只改任务范围内的文件；发现无关问题记下来，不要顺手修。
- 最终回复固定包含：改了什么 / 怎么验证的 / 未完成或风险。
