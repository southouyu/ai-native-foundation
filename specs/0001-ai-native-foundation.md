# 0001 AI-native 最小地基

- 状态：done
- 日期：2026-11-21

## 目标

建立一个可被 agent 使用、可被一条命令验证的最小工程地基。

## 非目标

- 不选定技术栈
- 不引入 spec 框架
- 不搭建多 agent 流程

## 验收标准（必须可执行）

- [x] `make doctor` 通过：必需文件齐全、JSON 合法、脚本可执行
- [x] `make check` 在无技术栈时通过结构自检
- [x] `make check` 在检测到 Node / Python / Go / Rust 时运行对应 lint / type / test
- [x] `AGENTS.md` 包含命令、边界、完成的定义
- [x] 编辑文件后自动运行快速检查（`.claude/settings.json` hook）

## 接口 / 数据模型

无。

## 风险与回滚

- 风险：hook 拖慢编辑；检测脚本误判技术栈。
- 回滚：删除 `.claude/settings.json` 中的 hooks；`check.sh` 的检测函数相互独立，可单独调整。
