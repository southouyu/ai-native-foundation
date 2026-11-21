SHELL := /bin/bash

.DEFAULT_GOAL := help
.PHONY: help setup dev check check-fast doctor selftest ci clean

help: ## 显示可用命令
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

setup: ## 安装依赖（按技术栈自动检测）
	@./scripts/setup.sh

dev: ## 启动开发服务
	@./scripts/dev.sh

check: ## 全量检查：lint + 类型 + 测试（提交前必须通过）
	@./scripts/check.sh

check-fast: ## 快速检查：只跑 lint/格式（hook 使用）
	@./scripts/check.sh --fast

doctor: ## 校验脚手架结构
	@./scripts/doctor.sh

selftest: ## 校验地基自身（fixture 测试）
	@bash tests/foundation/selftest.sh

ci: ## 本地复现 CI：doctor + setup + check + selftest
	@./scripts/doctor.sh
	@./scripts/setup.sh
	@./scripts/check.sh
	@bash tests/foundation/selftest.sh

clean: ## 清理本地产物
	@rm -rf node_modules .venv dist build target coverage .pytest_cache .ruff_cache
