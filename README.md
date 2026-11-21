# ai-native-foundation

> 原名 `vibe`。一个最小可用的 AI-native 工程地基（MVP）。

目标不是"用 AI 写代码"，而是让 AI **能自己判断做对了没有**，让你**能低成本验收**。

## 快速开始

```bash
make doctor     # 校验脚手架结构
make check      # 全量检查（当前无技术栈时只做结构自检）
make selftest   # 校验地基自身（fixture 测试）
make setup      # 确定技术栈后安装依赖
make ci         # 本地复现 CI：doctor + setup + check + selftest
```

## 结构

| 路径 | 作用 |
|---|---|
| `AGENTS.md` | 给 agent 的唯一事实来源（人写，保持短） |
| `CLAUDE.md` | Claude Code 入口，引用 AGENTS.md |
| `Makefile` | 唯一命令接口：setup / dev / check / doctor / selftest / ci |
| `scripts/check.sh` | 自动检测技术栈并跑 lint + 类型 + 测试 |
| `tests/foundation/` | 地基自测：用 fixture 验证 check.sh 的关键行为 |
| `specs/` | 每个功能的规格，验收标准必须可执行 |
| `docs/usage.md` | 新项目 / 已有项目的心智模型（人读） |
| `docs/playbook.md` | 可执行的操作手册（AI 读，逐 Phase + Gate） |
| `docs/scope.md` | 适用范围与非目标 |
| `docs/roadmap.md` | 未来扩展与触发器；先记录，后实施 |
| `docs/adr/` | 架构决策记录 |
| `playground/` | 一次性试验，默认丢弃 |
| `.claude/` | 权限、hooks、自定义命令 |

## 演进顺序

1. 确定技术栈 → `scripts/check.sh` 会自动接管
2. 写第一个 spec → 把验收标准变成测试
3. 测试变多后 → 加 CI 缓存；考虑 diff 范围的 mutation testing
4. 觉得 spec 流程有价值 → 再接 OpenSpec / Agent OS

**不做预设扩展**：eval、沙箱、可观测性等，等真实项目触发后再加。
完整清单见 `docs/roadmap.md`。

## License

MIT
