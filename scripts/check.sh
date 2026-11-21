#!/usr/bin/env bash
# 自动检测技术栈并运行 lint / 类型检查 / 测试。
# 用法：./scripts/check.sh [--fast]
#   --fast  只跑 lint / 格式检查（供编辑器 hook 使用）

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

FAST=0
[[ "${1:-}" == "--fast" ]] && FAST=1

START_TIME=$(date +%s)
failures=0
ran=0

run() {
  local name="$1"; shift
  local start end
  start=$(date +%s)
  ran=$((ran + 1))
  printf '▶ %s\n' "$name"
  if "$@"; then
    end=$(date +%s)
    printf '✓ %s (%ss)\n\n' "$name" "$((end - start))"
  else
    end=$(date +%s)
    printf '✗ %s (%ss)\n\n' "$name" "$((end - start))" >&2
    failures=$((failures + 1))
  fi
}

has_npm_script() {
  node -e "const p=require('./package.json');process.exit(p.scripts&&p.scripts['$1']?0:1)" 2>/dev/null
}

package_manager() {
  if [[ -f pnpm-lock.yaml ]] && command -v pnpm >/dev/null 2>&1; then
    echo pnpm
  elif [[ -f yarn.lock ]] && command -v yarn >/dev/null 2>&1; then
    echo yarn
  elif [[ -f bun.lock || -f bun.lockb ]] && command -v bun >/dev/null 2>&1; then
    echo bun
  else
    echo npm
  fi
}

detect_node() {
  [[ -f package.json ]] || return 1

  if [[ ! -d node_modules ]]; then
    echo "✗ package.json 存在但 node_modules 缺失。先执行 make setup。" >&2
    failures=$((failures + 1))
    return 0
  fi

  local pm
  pm="$(package_manager)"

  if [[ -x node_modules/.bin/biome ]]; then
    run "lint (biome)" node_modules/.bin/biome check .
  elif [[ -x node_modules/.bin/eslint ]]; then
    run "lint (eslint)" node_modules/.bin/eslint .
  elif has_npm_script lint; then
    run "lint ($pm)" "$pm" run lint
  fi

  if [[ -f tsconfig.json && -x node_modules/.bin/tsc ]]; then
    run "typecheck (tsc)" node_modules/.bin/tsc --noEmit
  fi

  if [[ $FAST -eq 0 ]]; then
    if [[ -x node_modules/.bin/vitest ]]; then
      run "test (vitest)" node_modules/.bin/vitest run
    elif has_npm_script test; then
      run "test ($pm)" "$pm" run test
    fi
  fi
  return 0
}

detect_python() {
  [[ -f pyproject.toml || -f requirements.txt ]] || return 1

  local ruff="" pyright="" mypy="" pytest=""

  if [[ -x .venv/bin/ruff ]]; then
    ruff=".venv/bin/ruff"
  elif command -v ruff >/dev/null 2>&1; then
    ruff="$(command -v ruff)"
  fi

  if [[ -x .venv/bin/pyright ]]; then
    pyright=".venv/bin/pyright"
  elif command -v pyright >/dev/null 2>&1; then
    pyright="$(command -v pyright)"
  fi

  if [[ -x .venv/bin/mypy ]]; then
    mypy=".venv/bin/mypy"
  elif command -v mypy >/dev/null 2>&1; then
    mypy="$(command -v mypy)"
  fi

  if [[ -x .venv/bin/pytest ]]; then
    pytest=".venv/bin/pytest"
  elif command -v pytest >/dev/null 2>&1; then
    pytest="$(command -v pytest)"
  fi

  if [[ -n "$ruff" ]]; then
    run "lint (ruff)" "$ruff" check .
  fi

  if [[ -n "$pyright" && -f pyrightconfig.json ]]; then
    run "typecheck (pyright)" "$pyright"
  elif [[ -n "$mypy" ]] && grep -q '^\[tool\.mypy\]' pyproject.toml 2>/dev/null; then
    run "typecheck (mypy)" "$mypy" .
  fi

  if [[ $FAST -eq 0 && -n "$pytest" ]]; then
    local first_test
    first_test="$(find . \
      \( -path ./.venv -o -path ./node_modules -o -path ./.git \) -prune -o \
      \( -name 'test_*.py' -o -name '*_test.py' \) -print -quit)"
    if [[ -n "$first_test" ]]; then
      run "test (pytest)" "$pytest" -q
    fi
  fi
  return 0
}

detect_go() {
  [[ -f go.mod ]] || return 1
  command -v go >/dev/null 2>&1 || return 1

  run "vet (go)" go vet ./...
  if [[ $FAST -eq 0 ]]; then
    run "test (go)" go test ./...
  fi
  return 0
}

detect_rust() {
  [[ -f Cargo.toml ]] || return 1
  command -v cargo >/dev/null 2>&1 || return 1

  run "clippy (cargo)" cargo clippy --all-targets -- -D warnings
  if [[ $FAST -eq 0 ]]; then
    run "test (cargo)" cargo test
  fi
  return 0
}

run "doctor" ./scripts/doctor.sh

detect_node || true
detect_python || true
detect_go || true
detect_rust || true

stack=0
[[ -f package.json || -f pyproject.toml || -f requirements.txt || -f go.mod || -f Cargo.toml ]] && stack=1

stack_checks=$((ran - 1))
if [[ $stack -eq 1 && $stack_checks -eq 0 ]]; then
  if [[ $FAST -eq 1 ]]; then
    echo "⚠ 快速模式：没有可跑的 lint/类型检查（测试已跳过）" >&2
  elif [[ $failures -eq 0 ]]; then
    echo "✗ 检测到技术栈，但没有可运行的检查。先执行 make setup，或安装 lint / 类型 / 测试工具。" >&2
    failures=$((failures + 1))
  fi
fi

total=$(( $(date +%s) - START_TIME ))
if (( total > 60 )); then
  echo "⚠ 总耗时 ${total}s，超过 60 秒预算；考虑拆分或加缓存。" >&2
fi

echo "----------------------------------------"
if [[ $failures -eq 0 ]]; then
  if [[ $ran -eq 1 ]]; then
    echo "check: 通过（仅结构自检，未验证代码；${total}s）"
  else
    echo "check: 通过（执行了 $ran 项检查；${total}s）"
  fi
  exit 0
else
  echo "check: 失败（$failures 项未通过；${total}s）" >&2
  exit 1
fi
