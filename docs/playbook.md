# Playbook — 给 AI agent 的执行手册

> 读者是 AI。人类版见 `docs/usage.md`。
> 本文是执行流程的唯一事实来源；逐 Phase 进行，不得跳步。

## 执行规则

1. 一次只做一个 Phase。通过 Gate 才进入下一个。
2. Gate 失败：停止，输出「失败命令 + 关键输出 + 建议下一步」，等待人类决定。不要绕过、不要删测试。
3. 除非 Phase 明确允许，不修改业务代码。
4. 不新增依赖、不全仓格式化、不改 CI 供应商配置，除非 Phase 明确允许。
5. 缺失信息先问，不要猜。
6. 每个 Phase 结束输出固定三段：做了什么 / 验证命令与结果 / 待人工确认。

## 路径判定

先运行：

```bash
git status --short
ls -1
test -f package.json && echo node
test -f pyproject.toml && echo python
test -f go.mod && echo go
test -f Cargo.toml && echo rust
find src -type f ! -name '.gitkeep' 2>/dev/null | head
```

判定：

| 条件 | 路径 |
|---|---|
| `src/` 无业务文件，且无构建文件 | GREENFIELD |
| 有构建文件，或 `src/` 有业务文件 | BROWNFIELD |
| 两者都像 / 不确定 | 按 BROWNFIELD，并询问人类 |

输出判定和依据，等待人类确认后继续。

---

## A. GREENFIELD

### A0 收集输入（问人类，不要猜）

需要：项目一句话、技术栈、运行时版本、包管理器、目标平台。

### A1 建立可运行骨架

1. 按技术栈初始化项目。
2. 配置 formatter / lint、类型检查、测试框架。
3. 提供 `dev`、`test`、`lint` 命令（脚本或等价物）。
4. 运行 `make setup && make check`。

Gate A1：`make check` 退出码为 0，且至少执行了一项真实检查（不是只有 doctor）。

### A2 证明检查会失败

1. 临时写一个必定失败的测试，或故意改坏一行。
2. 运行 `make check`，确认退出码非 0。
3. 恢复代码，再运行，确认退出码为 0。

Gate A2：观察到红 → 绿。若无法观察到红，停止并报告。

### A3 第一个功能

1. `/spec <功能名>`，交人工确认。
2. 为第一条验收标准写失败测试。
3. 实现到测试通过。
4. 运行 `make check`。
5. 小步提交。

Gate A3：`make check` 绿；spec 状态为 done；测试在无网络时稳定运行。

### A4 开启自动门禁

1. 确认 `.claude/settings.json` 的 hook 生效。
2. 确认 CI 执行 `make doctor && make setup && make check && make selftest`。
3. 将 CI 设为 blocking。

Gate A4：新会话中编辑文件会触发 `make check-fast`；CI 绿；`make selftest` 绿。

### A5 收尾

1. 更新 `AGENTS.md`：项目、技术栈、实际命令。
2. 删除不适用的占位内容。
3. 按报告模板输出。

---

## B. BROWNFIELD

### B0 收集输入（问人类，不要猜）

- 安装 / 启动 / 测试 / lint / 类型检查的现有命令
- 当前哪些检查是红的、哪些是 flaky
- 本次允许改动的范围
- 是否已有 Makefile / CI / AGENTS.md

### B1 接管现状（只包装，不加规则）

1. 记录 baseline：

   | 命令 | 退出码 | 耗时 | 通过 / 失败数 |
   |---|---|---|---|

2. 若已有 Makefile：增量添加 target，**不覆盖**。
3. 若无：复制本脚手架的 `Makefile` 和 `scripts/`。
4. 在 `scripts/check.sh` 中新增检测函数，只调用现有命令：

```bash
detect_<stack>() {
  <检测文件条件> || return 1
  run "test (<name>)" <现有测试命令>
  run "lint (<name>)" <现有 lint 命令>
  return 0
}
```

5. 在调用区加 `detect_<stack> || true`。

禁止：新增 lint 规则、全仓格式化、升级依赖、改业务代码。

Gate B1：`make check` 与现有 CI 命令等价；baseline 已记录；没有产生业务代码 diff。

### B2 建立上下文

1. 只读调研：目录、构建文件、README、CI、最近 20 个 commit。
2. 产出 `AGENTS.md` 草案（≤ 60 行），只写代码里看不出来的内容。
3. 交人类确认，按反馈修改。
4. 合并已有 `AGENTS.md` / `CLAUDE.md`，不覆盖。

Gate B2：人类确认；`make doctor` 绿。

### B3 CI advisory

1. 增加 `make check` job，失败不阻断。
2. hook 保持关闭，或只对改动文件执行 lint。

Gate B3：CI 能产出报告；人类确认暂不阻断。

### B4 基线清理

1. 把失败分为：真 bug / 环境问题 / 已知债务。
2. 真 bug 报告给人类，不擅自修。
3. 已知债务 quarantine，但必须可见：记录 issue 或 `KNOWN_FAILURES.md`，禁止静默忽略。
4. 不做与当前目标无关的重构。

Gate B4：`make check` 绿，或所有剩余失败都有可见记录。

### B5 收紧

1. 改哪块代码，先补哪块 characterization test。
2. 新功能走 spec；老代码不补回溯 spec。
3. 开 hook；CI 改 blocking；lint 改为 diff 范围。
4. 连续 3 次改动通过 check 后，视为稳定。

Gate B5：三次连续改动均 `make check` 绿，且有测试。

---

## C. 每次任务（通用）

0. 立卡：按 `docs/human-loop.md` 填任务卡（类型、尺寸、归属），通过 D1 后再继续。
1. 读 `AGENTS.md` + 相关 `specs/*.md`。
2. 判断模式：

| 任务 | 模式 |
|---|---|
| 新功能 > 半天 | spec → 测试 → 实现 |
| 小改动 | 直接改 + 测试 |
| Bug | 复现测试 → 修 |
| 重构 | 特征测试 → 改 |
| 探索 | `playground/` |
| 架构决策 | 新增 ADR |

3. 先写失败测试。
4. 实现，过程中用 `make check-fast`。
5. 结束前 `make check`；改动 `scripts/` 或 `Makefile` 时再跑 `make selftest`。
6. 准备四项证据（见 `docs/human-loop.md`），通过 D3 后再提交；D3 只审证据，不逐行看 diff。
7. 小步提交；更新 spec 状态。

## D. 停止条件（必须问人类）

- 需要新增依赖
- 需要改 CI 供应商 / 部署配置
- 需要改数据库迁移或生产配置
- 基线失败原因不明确
- 需要删除或跳过测试
- 验收标准有歧义
- 改动范围超过当前 spec

## E. 报告模板

```text
路径：GREENFIELD | BROWNFIELD
Phase：<当前>
做了什么：...
验证：make check → 通过/失败（附关键输出）
待确认：...
风险 / 未完成：...
```

---

## F. 地基验收（人类在项目中验证时使用）

- [ ] 故意改坏代码 → `make check` 返回非 0
- [ ] 恢复 → `make check` 返回 0
- [ ] 删除 `AGENTS.md` → `make doctor` 返回非 0
- [ ] 修改任意源文件 → hook 触发 `make check-fast`
- [ ] `make check` 耗时 < 60 秒
- [ ] 连续 3 个任务，AI 没有跳过 `make check`
- [ ] spec 的每条验收标准都能指向一个测试
