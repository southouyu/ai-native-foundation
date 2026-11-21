#!/usr/bin/env bash
# 校验脚手架结构：必需文件、脚本权限、JSON 合法性。

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail=0

require_file() {
  if [[ -e "$1" ]]; then
    printf '✓ %s\n' "$1"
  else
    printf '✗ 缺少 %s\n' "$1" >&2
    fail=1
  fi
}

require_exec() {
  if [[ -x "$1" ]]; then
    printf '✓ %s 可执行\n' "$1"
  else
    printf '✗ %s 不可执行（chmod +x）\n' "$1" >&2
    fail=1
  fi
}

echo "== 必需文件 =="
for f in AGENTS.md CLAUDE.md README.md Makefile \
         scripts/check.sh scripts/setup.sh scripts/dev.sh scripts/doctor.sh \
         docs/architecture.md docs/playbook.md specs/_template.md .claude/settings.json; do
  require_file "$f"
done

echo
echo "== 脚本权限 =="
for f in scripts/check.sh scripts/setup.sh scripts/dev.sh scripts/doctor.sh; do
  require_exec "$f"
done

echo
echo "== 配置合法性 =="
if python3 -c "import json;json.load(open('.claude/settings.json'))" 2>/dev/null; then
  echo "✓ .claude/settings.json 是合法 JSON"
else
  echo "✗ .claude/settings.json 不是合法 JSON" >&2
  fail=1
fi

echo
if [[ $fail -eq 0 ]]; then
  echo "doctor: 通过"
else
  echo "doctor: 失败" >&2
fi
exit $fail
