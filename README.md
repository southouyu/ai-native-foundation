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

## 快速体验（5 分钟）

```bash
git clone https://github.com/southouyu/ai-native-foundation.git
cd ai-native-foundation

make doctor     # 校验脚手架结构
make check      # 当前没有技术栈，只做结构自检
make selftest   # 校验地基自身（5 个 fixture 场景）
```

看到下面两行就说明地基是好的：

```text
check: 通过（仅结构自检，未验证代码；0s）
selftest: 通过
```

> **注意**：`make doctor` 只校验文件结构；`make check` 会先跑 doctor，再按技术栈自动检测并执行 lint / 类型 / 测试。
> 没有技术栈时，绿灯只代表"脚手架完整"；看到"仅结构自检，未验证代码"就说明没有真正检查代码。

---

## 三种使用方式

| 你的情况 | 看哪一节 |
|---|---|
| 想先看看这套东西长什么样 | [快速体验](#快速体验5-分钟) |
| 要开一个新项目 | [新项目怎么用](#新项目怎么用) |
| 已有项目，想加一层验证 | [已有项目怎么用](#已有项目怎么用) |
| 需求怎么管理 | [需求管理](#需求管理) |
| 需求定义后怎么开发、测试、自动化 | [开发流程](#开发流程) |
| 每个文件是干什么的 | [文档与目录](#文档与目录) |

---

## 核心概念

| 概念 | 作用 | 谁维护 |
|---|---|---|
| `AGENTS.md` | AI 的规则与上下文 | 人写，保持 60 行内 |
| `specs/` | 每条需求的工程契约，验收标准必须可执行 | AI 起草，人确认 |
| `make check` | 唯一验证入口：lint + 类型 + 测试 | 脚本自动检测 |
| `docs/human-loop.md` | D1/D2/D3、任务卡、证据包、度量 | 人 |
| CI | 自动门禁，跑同一条命令 | 自动 |

---

## 新项目怎么用

### 第 0 步：建目录并复制脚手架

推荐**一个项目一个目录、一个仓库**：

```text
D:\Project\
├── vibe_coding\
│   └── ai-native-foundation\      # 只读模板，保持干净
└── my\
    ├── pet-app\                   # 新项目 1（脚手架副本）
    └── todo-app\                  # 新项目 2（另一份副本）
```

```bash
# 1. 建项目目录
mkdir -p "D:/Project/my/pet-app"

# 2. 复制脚手架；source/. 才能把 .claude、.github、.gitignore 等隐藏文件一起复制
cp -R "D:/Project/vibe_coding/ai-native-foundation/." "D:/Project/my/pet-app/"

# 3. 断开与模板仓库的关系
cd "D:/Project/my/pet-app"
rm -rf .git
git init
```

也可以先 `git clone` 到项目目录，再执行 `rm -rf .git && git init`。

不要复制 `playground/` 里的临时内容；不要把脚手架放在 `my` 根目录让多个项目共享 `scripts/`。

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
项目已有自定义测试命令时，也用 `detect_*` 包装，不要硬套 pytest / npm test。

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

### 第 5 步：接反馈与 CI

- 编辑器 hook 已默认开启（`.claude/settings.json`），每次编辑后跑 `make check-fast`；这是**反馈**，不会强制拦截保存
- CI 已配置为 `make doctor && make setup && make check && make selftest`
- GitHub 上把 CI 设为 required check；用 Jenkins 的话，在现有 job 里执行 `make ci` 即可

> 脚手架搭好之后，日常怎么开发见 [开发流程](#开发流程)。

### 项目与脚手架的隔离

隔离不是自动发生的，靠下面 5 层做出来：

| 隔离层 | 做法 | 说明 |
|---|---|---|
| 目录 | 每个项目复制一份脚手架 | 项目里的 `scripts/`、`docs/`、`Makefile` 都是自己的副本 |
| Git | `rm -rf .git` 后 `git init` | 独立历史和远程，不会推到模板仓库 |
| 运行环境 | `.venv` / `node_modules` 放在项目根 | 依赖和构建产物都在项目内 |
| AI 上下文 | 项目根目录的 `AGENTS.md` / `CLAUDE.md` | 加载项目规则，不加载模板目录的规则 |
| 密钥 | `.env`、`config/*.ini` 放项目内并 gitignore | 不提交、不共享 |

**不建议**用 submodule、软链接或共享父目录：那会让多个项目依赖同一份可变脚手架，接近 monorepo，脚手架不支持。

**复制后除了第 1–5 步，还要：**

- 删除 `specs/0001-ai-native-foundation.md`、`0002-mvp-hardening.md`，保留 `_template.md`
- 把 `README.md` 改成自己的项目说明
- 按技术栈补充 `.gitignore`
- 用 Jenkins 的话，把 CI 文件替换为在现有 job 里跑 `make ci`

**脚手架升级：** 复制是单向的，模板后续改动不会自动同步。复制时记录模板提交：

```bash
git -C "D:/Project/vibe_coding/ai-native-foundation" rev-parse --short HEAD
```

把结果写进项目 `docs/scaffold-baseline.md`；需要升级时手动 diff 模板和项目的 `Makefile`、`scripts/`、`docs/`，只挑需要的改动。

**常见错误：**

- 忘了 `rm -rf .git` → 项目继承模板历史和远程
- 用 `cp -R source dest` 漏掉隐藏文件 → `.claude/`、`.github/` 丢失
- 多个项目共享一份 `scripts/` → 一处改动全部受影响
- 在 `my` 根目录跑 `make` → 脚本找不到项目根或跑错项目
- 直接改模板来适配某个项目 → 模板失去通用性

---

## 已有项目怎么用

**不要整体覆盖。** 按三个阶段移植：先让现状可重复，再让改动可验证，最后才提高标准。

### 接入前检查

- [ ] 工作区干净（先 commit / stash，避免接入分支混入业务改动）
- [ ] 记录基线：安装、启动、测试、lint、类型的命令、退出码、耗时、通过/失败数
- [ ] 找出项目实际使用的测试命令（可能不是 pytest / npm test）
- [ ] 确认 `make` 可用；Windows 用 Git Bash + make 或 WSL
- [ ] 盘点已有 `AGENTS.md` / `CLAUDE.md` / 流程文档，后续合并而不是覆盖

### 阶段 1：接管现状（半天到 1 天，不改业务代码）

1. 开分支：`git checkout -b chore/ai-foundation`
2. 记录基线，填一张表：

   | 命令 | 现状 | 说明 |
   |---|---|---|
   | 安装 | `npm ci` | |
   | 启动 | `npm run dev` | |
   | 测试 | `npm test` | 120 通过 / 3 失败，45 秒 |
   | lint | `npm run lint` | 本来就红 |
   | 类型 | `npx tsc --noEmit` | 12 个错误 |

3. 只复制 `Makefile` 和 `scripts/`。**已有 Makefile 就增量添加 target，不要覆盖。**
4. 在 `scripts/check.sh` 里加检测函数，只调用项目现有命令：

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

> 只复制 Makefile 和 scripts 后，`make doctor` 还会要求 `AGENTS.md`、`docs/playbook.md`、
> `specs/_template.md`、`docs/architecture.md`、`.claude/settings.json`。存量项目要么按现有结构
> 改造 doctor，要么补最小占位文件。

> 禁止：加新 lint 规则、全仓格式化、升级依赖、改业务代码。依赖很重的项目先记录 `pip freeze` / `npm ls`，不要直接跑 `make setup` 重装。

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

> 更多细节见 `docs/usage.md` 与 `docs/playbook.md`。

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

`specs/_template.md` 已包含：状态、来源/确认人、验收方式、目标、非目标、验收标准、待定问题、接口/数据模型、风险与回滚。

---

## 开发流程

> 需求定义完成 = spec accepted + 验收标准可执行。以下流程适用于新项目和已有项目。
> 执行细节见 `docs/playbook.md`，人侧决策点见 `docs/human-loop.md`。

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

| 步骤 | AI 做 | 人做 | 产出文档 | 人投入 |
|---|---|---|---|---|
| 1. D1 立卡 | 起草任务卡：目标、非目标、验收、禁改边界、停止条件、类型、归属、预算 | 定范围、优先级、归属、风险；通过 D1 | 任务卡 | 2–5 分钟 |
| 2. D2 冻结 | 起草 spec；高风险任务写 3–5 行计划摘要 | 确认验收可执行、非目标、边界、计划；通过 D2 | `specs/<name>.md`（accepted）+ 计划摘要 | ≤10 分钟 |
| 3. 失败测试 | 按验收标准写测试，跑出红色 | 可选：抽检一条"验收 ↔ 测试"映射 | 测试文件 + 红色 `make check` 输出 | 0–5 分钟 |
| 4. 实现 | 写代码；`make check-fast`；修到全绿 | 原则上不介入；只裁决停止条件 | 代码 + 必要注释 | 0 |
| 5. D3 证据 | 整理证据包 | 审证据和风险，决定合并/打回 | 证据包（写进 PR 或变更记录） | ≤10 分钟 |
| 6. 提交 | 提交；更新 spec 状态；记录度量 | 授权 commit / push | commit + spec done + 度量行 | 1–2 分钟 |

**硬规则：**

1. 任务 ≤ 半天、≤10 个文件；超了先拆。
2. 验收标准必须写成"条件 → 行为 → 测试"；写不出来就不进入开发。
3. 测试先跑红；一写就绿要停下来确认。不得删测试、跳过测试、改期望值。
4. 连续 2 次 `make check` 不过就停，拆任务或转人工。
5. 人只看证据，不逐行看 diff。
6. 一个任务一个小 commit，保证可单独回滚。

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

> 任务卡、计划摘要、证据包是"内容要求"，不一定是独立文件：可以放进 spec、PR 描述或变更记录。
> 实现阶段只有这些情况需要人裁决：新增依赖、改公共接口/数据模型、改生产配置或迁移、验收有歧义、超出 spec、连续 2 次检查不过。

### 测试与自动化

#### 测试的三个时间点

| 时间点 | 测什么 | 谁做 |
|---|---|---|
| 开发前 | 先写验收测试，确认红 | AI，人可抽检 |
| 开发中 | `make check-fast` + 定向测试 | AI |
| 开发后 | 全量 `make check` + CI + 人工验收 + 回归 | 自动 + 人 |

**测试不是开发完才开始。** 开发前写验收测试，开发中持续跑，开发后做全量验证和人工验收。

#### 测试分层

| 层级 | 测什么 | 谁写 | 何时跑 | 自动化 |
|---|---|---|---|---|
| 单元测试 | 函数/类行为 | AI | 每次 `make check` | ✅ |
| 集成/契约测试 | API、数据库、模块间 | AI | 每次 `make check` | ✅ |
| 端到端/验收测试 | 业务主流程 | AI（少量） | CI 或手动 | ✅/半自动 |
| 基线/回归 | 输出与金标准对比 | AI/工具 | 数据/流水线改动、发布前 | ✅ |
| 人工验收 | 业务语义、UX、外部系统 | 人 | 开发完成后 | ❌ |
| 探索性测试 | 边界、异常、真实数据 | 人 | 发布前 | ❌ |

`make check` 负责"代码层面做对了没有"；人工验收负责"业务上是不是要的东西"。两者不能互相替代。

#### 开发完成后的测试

1. 全量 `make check`：lint + 类型 + 测试全绿。
2. CI：在 Jenkins / GitHub Actions 跑同一命令，失败阻断合并。
3. 回归/基线：数据类项目用 `baseline_diff` 对比金标准；UI 用截图对比。
4. 人工验收：业务主流程、异常场景、真实数据、UX。
5. 探索性测试：边界、并发、外部系统异常。

#### 自动化怎么实现

| 环节 | 自动化方式 | 触发 |
|---|---|---|
| lint / 格式 | `make check-fast` | 编辑后 hook |
| 类型检查 | `make check` | 手动 / CI |
| 单元/集成测试 | `make check` | 手动 / CI |
| CI 门禁 | `make ci` | push / PR |
| 回归/基线 | `baseline_diff` | 手动 / CI |
| UI 视觉 | 截图对比 | 手动 / CI |
| 证据收集 | 命令原始输出 + AI 汇总 | 手动 |

- 本地唯一入口是 `make check`；CI 必须跑同一条命令。
- 技术栈不在自动检测范围时，补 `detect_*` 或项目自定义检查命令。
- 测试必须确定性：固定种子、隔离外部依赖、不依赖网络。
- 证据不是 AI 自证"通过"，而是可复核的原始输出。

#### 自动化不能替代什么

- 需求是否值得做
- 验收标准是否合理
- 业务语义 / UX
- 风险接受
- 合并 / 发布决策
- 探索性测试

### 失败与异常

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
| CI 红 | 回到实现，修到绿；不合并 |
| 人工验收失败 | 新建 Bug 任务，先写复现测试 |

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

## 文档与目录

| 路径 | 作用 |
|---|---|
| `AGENTS.md` | 给 AI 的规则与上下文（人写，保持短） |
| `CLAUDE.md` | Claude Code 入口，引用 `AGENTS.md` |
| `Makefile` | 唯一命令接口 |
| `scripts/check.sh` | 自动检测技术栈并跑 lint + 类型 + 测试 |
| `specs/` | 每个功能的规格，验收标准必须可执行 |
| `docs/architecture.md` | 架构说明 |
| `docs/adr/` | 架构决策记录 |
| `docs/playbook.md` | 给 AI 的逐步执行手册（Phase + Gate） |
| `docs/usage.md` | 新项目 / 已有项目的心智模型（人读） |
| `docs/human-loop.md` | 人侧决策点、任务卡、证据包与最小度量 |
| `docs/scope.md` | 适用范围与非目标 |
| `docs/roadmap.md` | 未来扩展与触发器 |
| `tests/foundation/` | 地基自测（fixture） |
| `playground/` | 一次性试验，默认丢弃 |
| `.claude/` | 权限、hooks、自定义命令 |

**文档形态：**

- **独立文件**：`AGENTS.md`、`CLAUDE.md`、`docs/architecture.md`、`docs/adr/`、`specs/_template.md`、`docs/playbook.md`、`docs/usage.md`、`docs/human-loop.md`、`docs/roadmap.md`、`docs/scope.md`
- **内嵌在 `docs/human-loop.md`**：任务卡、计划摘要、证据包、度量表
- **暂不内置**：变更记录模板、模块级 spec 树、PR 模板、CHANGELOG

脚手架刻意不把每个产物都做成独立文件，避免模板腐烂。同时有 5 个以上 spec 时，建议加 `specs/README.md` 索引；多人协作时再加 PR 模板。

> Windows 用户建议在项目里加 `.gitattributes`：`*.sh text eol=lf`、`Makefile text eol=lf`，否则脚本可能因 CRLF 报错。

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

## 参考

- Anthropic《The AI-native SDLC playbook》：https://claude.com/resources/articles/the-ai-native-sdlc-playbook

---

## License

MIT
