#!/usr/bin/env bash
# 새 feature 의 artifacts/<slug>/ 폴더를 만든다. /plan 명령이 자동 호출.
set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"

slug="${1:-}"
if [[ -z "$slug" ]]; then
  echo "Usage: $0 <feature-slug>" >&2
  exit 64
fi

if [[ ! "$slug" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "[new_feature] slug 형식 위반: '$slug' (kebab-case, [a-z0-9-] 만 허용)" >&2
  exit 65
fi

target="$PROJECT_DIR/artifacts/$slug"
if [[ -d "$target" ]]; then
  echo "[new_feature] '$slug' 이미 존재함: $target" >&2
  exit 66
fi

mkdir -p "$target"
echo "[new_feature] created: $target"
echo "[new_feature] next: /plan $slug 로 plan.md 작성 시작."
