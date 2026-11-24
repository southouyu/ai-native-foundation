# AGENTS.md

> 给 AI agent 的项目交接说明。只写代码和 README 里看不出来的东西。
> 规则变动直接改这个文件，不要只留在对话里。

## 项目

- 是什么：<一句话，待填>
- 阶段：MVP / 探索期
- 技术栈：<待填；未填时检查脚本只做结构自检>

## 命令（唯一入口）

- `make setup`　　　安装依赖（按技术栈自动检测）
- `make dev`　　　　启动开发服务
- `make check`　　　全量验证：lint + 类型 + 测试 ← 宣布完成前必须全绿
- `make check-fast`　只跑 lint/格式（编辑器 hook 使用）
- `make doctor`　　 校验脚手架结构
- `make selftest`　　校验地基自身（改 scripts/ 或 Makefile 后必须跑）
- `make ci`　　　　 本地复现 CI：doctor + setup + check + selftest

优先走这些命令。单个测试可以直跑，但宣布完成前必须跑 `make check`。

## 结构

- `src/`　　　　 产品代码
- `tests/`　　　 测试；验收标准优先落在这里
- `tests/foundation/`　地基自测（fixture）
- `specs/`　　　 每个功能一份规格（模板 `specs/_template.md`）
- `docs/`　　　 架构说明、适用范围、路线图与 ADR
- `playground/`　一次性试验，默认丢弃，不进入主分支

## 边界

- 不修改 `docs/adr/` 里已接受的决策；要覆盖就新增一条 ADR。
- 不提交 `.env`、密钥、构建产物；新增依赖前先说明理由。
- 不直接改生产配置或数据库迁移，除非任务明确要求。
- 不为通过检查而删除、跳过或弱化测试。
- 发现无关的问题：记录下来，不要顺手修。
- 不提前扩展：新能力先写进 `docs/roadmap.md`，等触发条件出现再做。

## 完成的定义（DoD）

1. `make check` 通过；改动 `scripts/`、`Makefile` 或 `.claude/` 时 `make selftest` 也通过；
2. spec 里至少一条验收标准有可执行测试；
3. 变更足够小，可单独回滚；
4. 公共接口变化已更新 `docs/`；
5. 最终回复包含：改了什么 / 怎么验证的 / 未完成或风险。

## 工作流

- 任务进循环前先按 `docs/human-loop.md` 立卡：类型、尺寸、归属；高风险任务人工确认后再执行。
- 高风险任务在 D2 时额外提交计划摘要：文件、顺序、风险、证明方式。
- Bug 修复必须附修复前就失败的测试；UI 变更附截图或设计稿对比。
- 接入新项目或已有项目：严格按 `docs/playbook.md` 逐 Phase 执行，通过 Gate 才能继续。
- 新功能：写 `specs/<name>.md` → 把验收标准变成测试 → 实现到全绿。
- 修 bug：先写能复现的失败测试，再修。
- 探索：在 `playground/` 里随便写，不要求测试；要保留时再迁移并补 spec。
- 不确定时先问，不要靠猜扩大改动范围。
