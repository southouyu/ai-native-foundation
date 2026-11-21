#!/usr/bin/env bash
# 启动开发服务。检测不到时打印手工配置位置。

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ -f package.json ]] && node -e "const p=require('./package.json');process.exit(p.scripts&&p.scripts.dev?0:1)" 2>/dev/null; then
  if [[ -f pnpm-lock.yaml ]] && command -v pnpm >/dev/null 2>&1; then
    exec pnpm run dev
  elif [[ -f yarn.lock ]] && command -v yarn >/dev/null 2>&1; then
    exec yarn run dev
  elif [[ -f bun.lock || -f bun.lockb ]] && command -v bun >/dev/null 2>&1; then
    exec bun run dev
  else
    exec npm run dev
  fi
fi

echo "未检测到启动命令。请编辑 scripts/dev.sh，填入项目实际的 dev 命令。"
echo "例如：uv run uvicorn app.main:app --reload"
