#!/usr/bin/env bash
# 校验地基自身：用 fixture 验证 check.sh 的核心行为。
# 运行：make selftest

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail=0

fixture() {
  local dir="$TMP/$1"
  mkdir -p "$dir"
  cp -R "$ROOT"/{.claude,docs,scripts,specs,AGENTS.md,CLAUDE.md,README.md,Makefile} "$dir"/
  echo "$dir"
}

expect() { # name expected_exit dir
  local name="$1" want="$2" dir="$3" got=0
  ( cd "$dir" && ./scripts/check.sh >/dev/null 2>&1 ) || got=$?
  if [[ "$got" -eq "$want" ]]; then
    echo "✓ $name"
  else
    echo "✗ $name（期望退出码 $want，实际 $got）"
    fail=1
  fi
}

# 1. 空骨架：只做结构自检，应通过
d="$(fixture empty)"
expect "空骨架：结构自检通过" 0 "$d"

# 2. 缺 AGENTS.md：doctor 必须失败
d="$(fixture no-agents)"
rm "$d/AGENTS.md"
expect "缺 AGENTS.md：check 失败" 1 "$d"

# 3. Node 测试失败：check 必须失败
d="$(fixture node-fail)"
mkdir -p "$d/node_modules"
printf '{"scripts":{"test":"exit 1"}}' > "$d/package.json"
expect "Node 测试失败：check 失败" 1 "$d"

# 4. Python 大目录回归：必须检测到并运行 pytest
#    守住 find | grep -q 在 pipefail 下漏检 20k 文件的 bug。
d="$(fixture python-many)"
printf '[project]\nname = "fixture"\n' > "$d/pyproject.toml"
mkdir -p "$d/bin" "$d/tests"
printf '#!/bin/sh\ntouch "%s/pytest-ran"\n' "$d" > "$d/bin/pytest"
chmod +x "$d/bin/pytest"
( cd "$d/tests" && seq 1 20000 | sed 's/^/test_/;s/$/.py/' | xargs touch )
( cd "$d" && PATH="$d/bin:$PATH" ./scripts/check.sh >/dev/null 2>&1 ) || true
if [[ -f "$d/pytest-ran" ]]; then
  echo "✓ Python 大目录：检测到 pytest"
else
  echo "✗ Python 大目录：漏检 pytest"
  fail=1
fi

# 5. 有技术栈但没有任何检查：必须失败（防止假绿）
d="$(fixture node-empty)"
mkdir -p "$d/node_modules"
printf '{"name":"fixture"}\n' > "$d/package.json"
expect "有技术栈但无检查：check 失败" 1 "$d"

echo "----------------------------------------"
if [[ "$fail" -eq 0 ]]; then
  echo "selftest: 通过"
  exit 0
else
  echo "selftest: 失败" >&2
  exit 1
fi
