# 路线图与扩展触发器

> 本文件记录「现在不做什么、什么时候做」。
> 原则：只在真实项目触发时增加复杂度；一次只加一根支柱；加完稳定两周再加下一个。

## 状态

- **Now（MVP，已完成）**：AGENTS.md、单命令验证、spec-lite、地基自测、适用范围、触发器。
- **Next（按触发条件）**：见下表。触发器没出现就不做。
- **Later（明确暂缓）**：eval、沙箱、可观测性、monorepo、多 agent、发布分发。
- **Non-goals（不做）**：产品判断、业务架构、云资源管理。

## 扩展触发器

| # | 触发条件（可观察） | 要加的东西 | 验收标准 | 为什么现在不做 |
|---:|---|---|---|---|
| 1 | 项目开始有 LLM 输出 / agent 行为 | `evals/` + `make eval` | 20–50 条真实 case；PR smoke advisory；faithfulness/成功率有基线 | 没有非确定性行为，做了是空转 |
| 2 | agent 要碰密钥或生产配置 | `.devcontainer/` + 细粒度权限 + gitleaks | 容器内跑 `make check`；无宿主目录挂载；密钥扫描进 CI | 单人本地开发暂无收益 |
| 3 | 有线上服务 | tracing / 日志 / 告警 / 成本台账 | 能按一次 trace 回放失败；P95 延迟与单位任务成本可见 | 还没有部署 |
| 4 | 出现第二个 package | 按目录的 check 矩阵 | 每个 package 独立 `check`，根目录聚合；总耗时仍 < 60 秒 | 单 package 检测足够 |
| 5 | 第二个人加入 | PR 模板 + CODEOWNERS + branch protection | PR 必须过 `make check` + 1 次 review | 单人没有审查成本 |
| 6 | CI 超过 10 分钟 | 依赖缓存 / 分片 / nightly | P95 < 10 分钟 | 目前不到 1 分钟 |
| 7 | 开始处理用户数据 | 数据分类、脱敏、删除机制、审计日志 | 有一页数据流图；删除请求可执行 | 现在没有数据面 |
| 8 | 引入外部依赖或暴露面 | Dependabot + `make audit` | 高危漏洞 0，7 天内修复 | 暂无可利用面 |
| 9 | agent 反复绕过检查 | Stop hook 强制 `make check`；测试数量守卫 | 红状态下 agent 无法结束任务 | 先靠纪律与评审 |
| 10 | `playbook.md` 超过 300 行 | 拆成 index + 分 Phase 文件 | 单文件 < 80 行，按路径加载 | 212 行目前可接受 |
| 11 | 同时使用多个 agent 工具 | 统一 AGENTS.md + 工具适配层 | 两个工具读同一事实源，行为一致 | 当前只用 Claude Code |
| 12 | 有 Windows 开发者 | WSL 说明或 shell 抽象 | Windows 上能跑 `make ci` | 当前 macOS / Linux |
| 13 | 需要对外分发 | 打包、版本、CHANGELOG、release workflow | 一条命令安装并跑通 `make doctor` | 现在还是模板，不是产品 |
| 14 | 同一手工流程重复 3 次 | `.claude/commands/` 或 skill | 一条命令完成，且写进 AGENTS.md | 避免过早规则膨胀 |
| 15 | 测试稳定但质量停滞 | 覆盖率门槛、diff 范围 mutation testing | 关键路径有变异测试；误报率可接受 | 先积累真实测试 |
| 16 | `AGENTS.md` 超过 60–100 行，或项目出现多个模块 | `.claude/rules/` 按路径加载 + 子目录 `CLAUDE.md` | 根 `AGENTS.md` ≤100 行；模块规则按需加载；`make doctor` 仍绿 | 单模块、`AGENTS.md` 仍短 |

## 优先级原则

1. 先文档 / 测试，后工具。
2. 一次只加一根支柱；加完稳定两周再加下一个。
3. 任何新增都必须能被 `make check` 或 `make selftest` 验证；不能验证的，先不自动化。
4. 触发器没出现就不做；出现了，先记录，再决定。

## 摩擦日志

每次真实项目结束后填一行。**连续出现两次的摩擦**才升级为触发器。

| 日期 | 项目 | 观察到的摩擦 | 决策（加 / 不加 / 待观察） |
|---|---|---|---|
| | | | |

## 待人工确认

- `.claude/settings.json` 的 allow 目前仍是 `Bash(make:*)`。
  建议人工审核后收窄为 `make check` / `make check-fast` / `make doctor` / `make setup` / `make selftest` / `make ci`。
  （受自修改保护限制，agent 不应自行扩写允许列表。）
