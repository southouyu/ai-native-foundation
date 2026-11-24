# ai-native-foundation

> 原名 `vibe`。一个最小可用的 AI-native 工程地基（MVP）。

目标不是"用 AI 写代码"，而是让 AI **能自己判断做对了没有**，让你**能低成本验收**。

一句话：**一份 AGENTS.md 约束 AI，一个 `make check` 验证改动，一份 spec 说清做什么。**

---

## 它解决什么问题

| 你遇到的情况 | 这套地基的答案 |
|---|---|
| AI 改完代码，你不知道对不对 | `make check` 一条命令跑完 lint + 类型 + 测试 |
| AI 总犯同样的错 | 把规则写进 `AGENTS.md`，而不是在对话里反复纠正 |
| 需求越做越偏 | 先写 `specs/`，验收标准必须变成测试 |
| 改完不敢提交 | 小步提交、可单独回滚、重大决策记 ADR |
| 不知道该不该加新工具 | 先看 `docs/roadmap.md` 的触发器，不提前堆复杂度 |

---

## 三种使用方式

| 你的情况 | 看哪一节 |
|---|---|
| 想先看看这套东西长什么样 | [快速体验](#快速体验5-分钟) |
| 要开一个新项目 | [新项目怎么用](#新项目怎么用) |
| 已有项目，想加一层验证 | [已有项目怎么用](#已有项目怎么用) |
| 脚手架搭好后每天怎么开发 | [开发流程](#开发流程) |
| 一个任务涉及哪些文档、人做什么 | [开发流程](#开发流程) |
| 需求怎么管理 | [需求管理](#需求管理) |

---

## 快速体验（5 分钟）

```bash
git clone https://github.com/southouyu/ai-native-foundation.git
cd ai-native-foundation

make doctor     # 校验脚手架结构
make check      # 当前没有技术栈，只做结构自检
make selftest   # 校验地基自身（5 个 fixture 场景）
```

看到这两行就说明地基是好的：

```text
check: 通过（仅结构自检，未验证代码；0s）
selftest: 通过
```

> **注意**：`make doctor` 只校验文件结构；`make check` 会先跑 doctor，再按技术栈自动检测并执行 lint / 类型 / 测试。
> 没有技术栈时，绿灯只代表"脚手架完整"；看到"仅结构自检，未验证代码"就说明没有真正检查代码。

---

## 新项目怎么用

### 第 0 步：复制脚手架

```bash
# 方式一：clone 后重新初始化 git
git clone https://github.com/southouyu/ai-native-foundation.git my-app
cd my-app
rm -rf .git
git init

# 方式二：直接复制目录
cp -R /path/to/ai-native-foundation my-app
cd my-app
rm -rf .git
git init
```

不要复制 `playground/` 里的临时内容。

### 第 1 步：填 `AGENTS.md`（人写，别让 AI 代写）

打开 `AGENTS.md`，只填这三行：

```markdown
## 项目

- 是什么：一个给宠物店用的预约系统
- 阶段：MVP
- 技术栈：Node 22 + TypeScript + Vitest + Biome
```

规则：**只写代码和 README 里看不出来的东西**，控制在 60 行以内。
写得越少越准，过期规则是负资产。

### 第 2 步：初始化技术栈

选一个，跑完再执行 `make setup && make check`：

| 技术栈 | 初始化命令 |
|---|---|
| Node / TypeScript | `npm init -y && npm i -D typescript @biomejs/biome vitest && npx tsc --init` |
| Python | `uv init && uv add --dev pytest ruff` |
| Go | `go mod init example.com/my-app` |
| Rust | `cargo init` |

```bash
make setup    # 安装依赖
make check    # 现在应该能跑真实的 lint / 类型 / 测试
```

**怎么判断它是真检查？** 看最后一行：

| 输出 | 含义 |
|---|---|
| `check: 通过（执行了 N 项检查；Xs）` | 检测到技术栈，真实检查已运行 |
| `check: 通过（仅结构自检，未验证代码；Xs）` | 没检测到技术栈，或检查工具没装，绿灯不算数 |
| `check: 失败（N 项未通过；Xs）` | 有真实检查没通过，先修 |

自动检测目前覆盖 **Node / Python / Go / Rust**。Java（Maven/Gradle）和 C++（CMake）不在识别范围，
需要在项目里补 `detect_*` 函数（见 `docs/playbook.md` B1），否则会一直显示"仅结构自检"的假绿。

### 第 3 步：证明检查会红

这一步不能省。**一个永远不会失败的检查，无法证明代码是对的。**
先看到红，才能相信后面的绿；如果 `make check` 从来没红过，它就不是检查，只是装饰。

```bash
# 随便写一个必定失败的测试，或故意改坏一行
make check          # 应该返回非 0
# 恢复代码
make check          # 应该返回 0
```

### 第 4 步：写第一个 spec

在 Claude Code 里：

```text
/spec 用户登录
```

或者直接复制 `specs/_template.md` 新建 `specs/0002-user-login.md`。

验收标准必须写成可执行的形式：

```markdown
- [ ] 当邮箱和密码正确时，返回 200 和 token；测试：`tests/auth/login.test.ts`
- [ ] 当密码错误时，返回 401 且不泄露用户是否存在；测试：`tests/auth/login.test.ts`
```

然后：**先写失败测试 → 让 AI 实现 → `make check` 全绿 → 提交**。

### 第 5 步：打开自动反馈与 CI 门禁

- 编辑器 hook 已默认开启（`.claude/settings.json`），每次编辑后跑 `make check-fast`；这是**反馈**，不会强制拦截保存
- CI 已配置为 `make doctor && make setup && make check && make selftest`
- 在 GitHub 上把 CI 设为 required check；用 Jenkins 的话，在现有 job 里执行 `make ci` 即可

### 日常循环

每个任务都走同一个循环：立卡 → spec → 计划摘要（高风险）→ 失败测试 → 实现 → 证据 → 提交。
完整的六步说明见下文 [开发流程](#开发流程)；人侧决策点、任务卡与最小度量见 `docs/human-loop.md`。

---

## 已有项目怎么用

**不要整体覆盖。** 按三个阶段移植，先让现状可重复，再逐步收紧。

### 阶段 1：接管现状（半天，不改任何业务代码）

1. 开分支：`git checkout -b chore/ai-foundation`
2. 记录基线，填一张表：

   | 命令 | 现状 | 说明 |
   |---|---|---|
   | 安装 | `npm ci` | |
   | 启动 | `npm run dev` | |
   | 测试 | `npm test` | 120 通过 / 3 失败，45 秒 |
   | lint | `npm run lint` | 本来就红 |
   | 类型 | `npx tsc --noEmit` | 12 个错误 |

3. 只复制 `Makefile` 和 `scripts/`。
   **如果项目已有 Makefile，增量添加 target，不要覆盖。**
4. 在 `scripts/check.sh` 里加一个检测函数，只调用你现有的命令：

   ```bash
   detect_myapp() {
     [[ -f package.json ]] || return 1
     run "test (myapp)" npm test
     run "lint (myapp)" npm run lint
     return 0
   }
   ```

   然后在调用区加 `detect_myapp || true`。
5. 跑 `make check`。**红也没关系**——这一步的目标是把"现在到底能不能跑"变成可重复的事实。

> 禁止：加新 lint 规则、全仓格式化、升级依赖、改业务代码。

### 阶段 2：补上下文与门禁（1–2 天）

1. 让 AI 只读调研：目录职责、启动/测试命令、约定、禁区、最近 20 个 commit。
2. **你人工写** `AGENTS.md`，控制在 1 页内，只写代码里看不出来的东西。
3. 已有 `AGENTS.md` / `CLAUDE.md` 要合并，不要覆盖。
4. CI 加一个 `make check` job，先设为 **advisory**（失败不阻断）。
5. hook 暂不开启，或只对改动文件跑 lint。

### 阶段 3：逐步收紧（2–4 周）

1. 把基线失败分类：真 bug / 环境问题 / 已知债务。
2. 已知债务可以 quarantine，但必须可见（issue 或 `KNOWN_FAILURES.md`），**禁止静默忽略**。
3. 改哪块代码，先补哪块 characterization test，再动结构。
4. 新功能一律走 spec + 测试；**老代码不补回溯 spec**。
5. 基线稳定后：开启 hook、CI 改 blocking、lint 改为 diff 范围。
6. 连续 3 次改动都通过 `make check`，视为稳定。

### 已有项目的三条禁忌

- ❌ 第一天全仓格式化 / 换 lint 规则
- ❌ 给所有历史代码补 spec
- ❌ 基线是红的时候开启自动 hook（AI 会被历史债务淹没）

---

## 开发流程

> 新项目和已有项目通用。执行细节以 `docs/playbook.md` 为准，心智模型见 `docs/usage.md`，
> 人侧决策点、任务卡与最小度量见 `docs/human-loop.md`。

### 起点检查

- [ ] `make check` 显示"执行了 N 项检查"，不是"仅结构自检"
- [ ] 亲眼见过一次红、一次绿
- [ ] `make selftest` 通过
- [ ] `AGENTS.md` 的项目、阶段、技术栈已填
- [ ] hook 或 CI 已接（GitHub Actions / Jenkins）

### 项目层

| 时机 | 做什么 | 产出 |
|---|---|---|
| 第 0 天 | 定模块边界、技术选型、接口与数据模型约定 | `docs/architecture.md`、ADR、最小接口/表结构 |
| 第 1 个任务 | 做一个纵向切片（表单 → 接口 → 校验 → 写库 → 返回），≤10 文件、≤半天 | 可运行的端到端链路 |
| 开始迭代 | 建立 3–5 个已澄清的任务卡 | 任务池 |
| 接 CI | GitHub 设 required check；Jenkins 在现有 job 里跑 `make ci` | 自动门禁 |

### 任务层：六步闭环

```text
立卡(D1) → spec + 计划(D2) → 失败测试 → 实现 → 证据(D3) → 提交
```

| 步骤 | 谁 | 时间 | 产出 |
|---|---|---|---|
| 1. 立卡 D1 | 产品 / 项目负责人 | 2–5 分钟 | 任务卡 |
| 2. spec + 计划 D2 | AI 起草，人确认 | ≤10 分钟 | spec accepted；高风险任务加计划摘要 |
| 3. 失败测试 | AI | 5–15 分钟 | 一次红色的 `make check` |
| 4. 实现 | AI | 30 分钟起 | 代码 + 绿色 `make check` |
| 5. 证据 D3 | AI 交，人审 | ≤10 分钟 | 通过 / 打回 |
| 6. 提交归档 | 人授权，AI 执行 | 2 分钟 | commit、spec done、度量行 |

**每步的硬规则：**

1. **立卡**：8 个字段，任务 ≤ 半天、≤10 个文件；安全 / 生产配置 / 迁移 / 公共接口 / 新依赖走人机协作。
2. **spec**：验收标准写成"条件 → 行为 → 测试"；非目标、禁改边界、待定问题归宿写清楚；高风险任务额外提交 3–5 行计划摘要（文件、顺序、风险、证明）。
3. **失败测试**：每条验收至少一个测试，先跑红；测试一写就绿要停下来确认。
4. **实现**：过程中用 `make check-fast`；不越界、不擅自加依赖；连续 2 次红就停，拆任务或转人工。
5. **证据**：四项常规证据（check 原始输出、验收↔测试映射、变更摘要、风险）+ 条件项（Bug 附修复前失败的测试，UI 附截图）；人只看证据，不逐行看 diff。
6. **提交**：一个任务一个小 commit；spec 状态改 done；记录人投入分钟、AI 返工次数、check 首次是否通过、缺陷数。

任务卡 8 个字段：

```text
目标：
非目标：
验收（条件 → 行为 → 对应测试）：
禁改边界：
停止条件：
类型：新功能 / 小改 / bug / 重构 / 探索 / 高风险
归属：AI 主导 / 人机协作 / 人工
人投入预算：__ 分钟
```

### 每步涉及哪些文档

| 步骤 | 核心文档 | 辅助文档 | 谁写 | 谁确认 |
|---|---|---|---|---|
| D1 立卡 | 任务卡 | 需求来源、`AGENTS.md` | AI 或人 | 人 |
| D2 spec + 计划 | `specs/<name>.md` | `docs/architecture.md`、ADR、模块 spec | AI | 人 |
| 失败测试 | 测试文件 + 红色 `make check` 输出 | 验收 ↔ 测试映射 | AI | 人可抽检 |
| 实现 | 代码 + 必要注释 | 接口变化时更新 `docs/` | AI | 不介入（停止条件除外） |
| D3 证据 | 证据包 | 变更记录 / PR 描述 | AI | 人 |
| 提交 | commit message、spec 状态 | ADR（架构决策） | AI 执行 | 人授权 |

> 任务卡、计划摘要、证据包是"内容要求"，不一定是独立文件；可以放进 spec、PR 描述或变更记录，避免同一件事写三遍。

### 人机分工

| 环节 | 人做什么 | AI 做什么 | 人投入 |
|---|---|---|---|
| D1 立卡 | 定范围、优先级、归属、风险 | 起草任务卡 | 2–5 分钟 |
| D2 冻结 | 确认验收可执行、非目标、边界、计划 | 起草 spec / 计划摘要 | ≤10 分钟 |
| 失败测试 | 可选：抽检一条验收 ↔ 测试映射 | 写测试、跑出红色 | 0–5 分钟 |
| 实现 | 原则上不介入 | 写代码、`make check-fast` | 0 |
| D3 合并 | 审证据和风险，决定合并 / 打回 | 整理证据包 | ≤10 分钟 |
| 提交 | 授权 commit / push | 提交、更新 spec 状态 | 1–2 分钟 |

人总计约 **20–30 分钟/任务**。实现阶段只有以下情况需要人裁决：

- 要新增依赖
- 要改公共接口 / 数据模型
- 要改生产配置或数据库迁移
- 验收标准有歧义
- 改动超出当前 spec
- 连续 2 次检查不过

### 文档地图：哪些是独立文件

**独立文件：**

- `AGENTS.md` / `CLAUDE.md`：AI 规则与上下文
- `docs/architecture.md`：架构说明
- `docs/adr/`：架构决策
- `specs/_template.md`：功能规格模板
- `docs/playbook.md`：AI 执行手册
- `docs/usage.md`：心智模型
- `docs/human-loop.md`：人侧决策点、任务卡、证据、度量
- `docs/roadmap.md` / `docs/scope.md`：路线图与适用范围

**内嵌在 `docs/human-loop.md`：**

- 任务卡、计划摘要、证据包、度量表

**暂不内置（按 `docs/roadmap.md` 触发器再加）：**

- 变更记录模板、模块级 spec 树、PR 模板、CHANGELOG

脚手架刻意不把每个产物都做成独立文件，避免模板腐烂。如果同时有 5 个以上 spec，建议加 `specs/README.md` 索引；多人协作时再加 PR 模板。

> Windows 用户建议在项目里加 `.gitattributes`：`*.sh text eol=lf`、`Makefile text eol=lf`，否则脚本可能因 CRLF 报错。

### 异常分支

| 情况 | 动作 |
|---|---|
| `make check` 连续 2 次红 | 停下，拆任务或转人工 |
| spec 中途要变 | 停止实现，更新 spec，重新 D2 |
| Bug | 先写复现测试（红），再修 |
| 重构 | 先补特征测试，保证行为不变 |
| 高风险任务 | D2 加计划摘要，人先批计划 |
| 要新增依赖 | 停下说明理由，人批准 |
| 探索 | 放 `playground/`，不要求测试 |
| 证据不足 | D3 不通过，补证据 |
| 测试偶发失败 | 立即修，不能忽略 |

### 日常节奏

| 周期 | 做什么 |
|---|---|
| 每个任务 | 走完六步，结束前必须绿 |
| 每天结束 | 不留红灯 |
| 每周 30 分钟 | 看 4 个指标，记摩擦日志，决定是否改 `AGENTS.md` |
| 每个功能完成 | spec 改 done；接口变了更新文档 |
| 里程碑 | `make ci` 全绿；做演示 / 验收 |

### 判断跑对没有

- [ ] 每个任务都有任务卡、spec、证据包
- [ ] 每个任务先红后绿
- [ ] 人每任务投入 ≤30 分钟（初期可放宽到 45）
- [ ] 你审的是证据，不是逐行代码
- [ ] 单任务 ≤10 个文件
- [ ] `make check` <60 秒
- [ ] 新规则写进了 `AGENTS.md`，不是只留在对话里

---

## 需求管理

> 需求池在仓库外，工程规格在仓库内。

脚手架只管理"需求变成可执行规格之后"的那一段：

```text
外部需求池（飞书 / issue / PRD）
  → D1 任务卡：做不做、范围、归属
  → D2 spec：目标、非目标、验收标准、待定问题
  → 测试：验收标准变成用例
  → D3 证据：证明做对了
  → spec 状态：draft → accepted → implementing → done
```

| 脚手架管 | 脚手架不管 |
|---|---|
| 单条需求的规格与验收 | 需求池、优先级排序、排期 |
| 需求状态（spec 状态字段） | 需求层级（Epic / Story） |
| 验收 ↔ 测试追溯 | 产品价值判断、评审会 |
| 待定问题必须有归宿 | 干系人签收流程 |
| 需求变更走 git diff + 状态 | 正式的需求变更审计 |

建议：

- 需求池用团队现有工具（飞书、issue、项目管理工具），不要搬进仓库；
- 仓库只放"已拍板的 spec"，讨论稿不要进 `specs/`；
- 已 accepted 的 spec 要改，新建版本或写变更记录，不要静默修改；
- 同时有 5 个以上 spec 时，加 `specs/README.md` 索引（ID、标题、状态、确认人）。

---

## 常用命令

| 命令 | 作用 | 什么时候用 |
|---|---|---|
| `make doctor` | 校验脚手架结构 | 刚接手、怀疑文件缺失时 |
| `make setup` | 按技术栈安装依赖 | clone 后、换依赖后 |
| `make check` | lint + 类型 + 测试 | **宣布完成前必须跑** |
| `make check-fast` | 只跑 lint/格式 | 编辑过程中、hook 使用 |
| `make selftest` | 校验地基自身 | 改 `scripts/` 或 `Makefile` 后 |
| `make ci` | 本地复现 CI | 推送前 |
| `make dev` | 启动开发服务 | 日常开发 |
| `make clean` | 清理构建产物 | 环境异常时 |

---

## 目录结构

| 路径 | 作用 |
|---|---|
| `AGENTS.md` | 给 AI 的唯一事实来源（人写，保持短） |
| `CLAUDE.md` | Claude Code 入口，引用 `AGENTS.md` |
| `Makefile` | 唯一命令接口 |
| `scripts/check.sh` | 自动检测技术栈并跑 lint + 类型 + 测试 |
| `tests/foundation/` | 地基自测（fixture） |
| `specs/` | 每个功能的规格，验收标准必须可执行 |
| `docs/usage.md` | 新项目 / 已有项目的心智模型（人读） |
| `docs/playbook.md` | 给 AI 的逐步执行手册（Phase + Gate） |
| `docs/human-loop.md` | 人侧决策点、任务卡与最小度量 |
| `docs/scope.md` | 适用范围与非目标 |
| `docs/roadmap.md` | 未来扩展与触发器 |
| `docs/adr/` | 架构决策记录 |
| `playground/` | 一次性试验，默认丢弃 |
| `.claude/` | 权限、hooks、自定义命令 |

---

## 我要改哪里？

| 我想…… | 改这里 |
|---|---|
| 让 AI 少犯某个错 | `AGENTS.md` 加一条规则 |
| 改验证命令 | `scripts/check.sh` 的 `detect_*` 函数 |
| 加一个日常命令 | `Makefile` |
| 记录一个架构决策 | `docs/adr/` 新增一条 ADR |
| 规划未来功能 | `docs/roadmap.md` |
| 调整人机决策点 / 任务卡 | `docs/human-loop.md` |
| 写功能规格 | `specs/<name>.md` |
| 做临时试验 | `playground/` |
| 调整 AI 权限 | `.claude/settings.json` |

---

## 什么时候不要用它

- monorepo（多 package 检测矩阵）
- Windows 原生 shell（建议 WSL）
- 多 agent 编排、LLM 行为评测
- 生产部署、密钥管理、合规审计

详见 `docs/scope.md`。这些能力都在 `docs/roadmap.md` 里，等真实项目触发后再加。

---

## 常见问题

**`make check` 显示"仅结构自检，未验证代码"是什么意思？**
没有检测到技术栈，或检查工具没装。这只说明脚手架完整，不说明代码正确；先确认不是假绿。

**为什么一定要先看到红？**
一个永远不会失败的检查无法证明代码是对的。先红后绿，才叫验证。

**一个任务需要哪些文档？**
任务卡、spec（M/L 级）、测试、证据包。它们可以是独立文件，也可以写进 spec、PR 或变更记录。详见[每步涉及哪些文档](#每步涉及哪些文档)。

**人到底要参与哪些环节？**
D1 立卡、D2 冻结、D3 合并；失败测试可抽检；实现阶段原则上不介入。详见[人机分工](#人机分工)。

**需求在哪里管理？**
需求池在外部工具，`specs/` 只放已确认的工程规格。详见[需求管理](#需求管理)。

**Java / C++ / Qt 能用吗？**
不能直接自动检测，需要补 `detect_*` 函数或自定义检查命令；否则会显示假绿。

**已有项目能直接复制吗？**
不能整体覆盖。按[已有项目怎么用](#已有项目怎么用)三阶段接管；只复制 Makefile 和 scripts 后，`make doctor` 需要按现有结构适配。

**任务卡、证据包有独立模板文件吗？**
没有，内嵌在 `docs/human-loop.md`，可直接复制代码块；规模变大再抽成 `docs/templates/`。

**Windows 上脚本报 `$'\r'` 怎么办？**
加 `.gitattributes`（`*.sh text eol=lf`、`Makefile text eol=lf`），或统一在 WSL 里运行。

---

## 参考

- Anthropic《The AI-native SDLC playbook》：https://claude.com/resources/articles/the-ai-native-sdlc-playbook

---

## License

MIT
