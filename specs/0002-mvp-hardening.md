# 0002 MVP 收口：让验证回路可信

- 状态：done
- 日期：2026-11-21
- 关联 ADR：`docs/adr/0002-mvp-hardening-and-trigger-based-evolution.md`

## 目标

在不增加新支柱的前提下，把现有验证回路做成「可信的」：
出错能被发现，绿灯有明确含义，地基脚本自身有回归测试。

## 非目标

- 不引入 eval、沙箱、可观测性
- 不做 monorepo / Windows 适配
- 不改业务流程与 spec 格式

## 验收标准（必须可执行）

- [x] `make selftest` 通过；覆盖空骨架、缺 AGENTS.md、Node 测试失败、Python 大目录、无检查假绿五个场景；测试：`tests/foundation/selftest.sh`
- [x] `make check` 始终先运行 doctor；缺少 AGENTS.md 时即使检测到技术栈也失败；测试：`tests/foundation/selftest.sh` 的 no-agents 用例
- [x] Python 测试检测不再受 `pipefail` + `grep -q` 影响；20k 文件下仍能运行 pytest；测试：`tests/foundation/selftest.sh` 的 python-many 用例
- [x] 无技术栈时输出「仅结构自检，未验证代码」；检测到技术栈但无任何检查时退出非 0
- [x] `make check` 输出每项耗时与总耗时；总耗时 > 60 秒时告警
- [x] `make ci` 可在本地复现 CI：doctor + setup + check + selftest
- [x] `.claude/settings.json` 的 deny 覆盖 `.env.*`、`*.pem`、`*.key`、`git push -f`
- [x] `docs/scope.md` 与 `docs/roadmap.md` 存在，触发器表可执行
- [x] 本地目录与远程仓库统一命名为 `ai-native-foundation`

## 接口 / 数据模型

- 新增 Makefile target：`selftest`、`ci`
- 新增测试入口：`tests/foundation/selftest.sh`
- `check.sh` 退出码语义不变：0 通过，非 0 失败

## 风险与回滚

- 风险：`make check` 比以前更严格，已有项目可能第一次失败。
  - 回滚：删除 `check.sh` 中 `run "doctor"` 与 `stack_checks` 分支，恢复上一版。
- 风险：`make selftest` 创建 20k 临时文件，慢机器上约 2–5 秒。
  - 回滚：把该用例的文件数降到 5000；或标记为可选。
- 风险：`.claude/settings.json` 的权限收紧尚未完成（受自修改保护限制）。
  - 处理：保留 `Bash(make:*)`，由人类在审核后手动改为显式 target 白名单。
