---
description: 创建或更新一个功能规格（不写代码）
argument-hint: <功能名>
---

为 `$ARGUMENTS` 创建或更新规格：

1. 读取 `specs/_template.md`。
2. 检查 `specs/` 是否已有同名文件；有则更新，没有则创建 `specs/<kebab-case>.md`。
3. 验收标准必须写成可执行的形式：条件 → 行为 → 对应测试文件。
4. 不要修改 `src/`、`tests/` 或其他代码。
5. 完成后列出：新增/修改的 spec、仍待确认的问题。
