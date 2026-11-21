#!/usr/bin/env bash
# 按技术栈安装依赖。幂等，可重复执行。

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ -f package.json ]]; then
  if [[ -f pnpm-lock.yaml ]] && command -v pnpm >/dev/null 2>&1; then
    echo "▶ pnpm install"; pnpm install
  elif [[ -f yarn.lock ]] && command -v yarn >/dev/null 2>&1; then
    echo "▶ yarn install"; yarn install
  elif [[ -f bun.lock || -f bun.lockb ]] && command -v bun >/dev/null 2>&1; then
    echo "▶ bun install"; bun install
  else
    echo "▶ npm install"; npm install
  fi
fi

if [[ -f pyproject.toml || -f requirements.txt ]]; then
  if [[ -f uv.lock ]] && command -v uv >/dev/null 2>&1; then
    echo "▶ uv sync"; uv sync
  elif [[ -f poetry.lock ]] && command -v poetry >/dev/null 2>&1; then
    echo "▶ poetry install"; poetry install
  elif [[ -f requirements.txt ]]; then
    [[ -d .venv ]] || python3 -m venv .venv
    echo "▶ pip install -r requirements.txt"
    .venv/bin/pip install -r requirements.txt
  else
    [[ -d .venv ]] || python3 -m venv .venv
    echo "▶ pip install -e ."
    .venv/bin/pip install -e .
  fi
fi

if [[ -f go.mod ]] && command -v go >/dev/null 2>&1; then
  echo "▶ go mod download"; go mod download
fi

if [[ -f Cargo.toml ]] && command -v cargo >/dev/null 2>&1; then
  echo "▶ cargo fetch"; cargo fetch
fi

if [[ ! -f package.json && ! -f pyproject.toml && ! -f requirements.txt && ! -f go.mod && ! -f Cargo.toml ]]; then
  echo "未检测到技术栈。确定技术栈后，make setup 会自动接管。"
fi
