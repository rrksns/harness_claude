#!/usr/bin/env bash
# PreToolUse(Write|Edit) 훅. execute 단계 진입 전 prd.md 존재를 강제한다.
# - artifacts/, docs/, templates/, .claude/, scripts/, tests/, *.md, *.json, *.yml/.yaml, .gitignore 등 메타 파일은 통과
# - 그 외 소스 코드성 파일은 활성 feature의 prd.md가 있어야 통과
set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
ART_DIR="$PROJECT_DIR/artifacts"

payload="$(cat || true)"
[[ -z "$payload" ]] && exit 0

extract_path() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$payload" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' 2>/dev/null
  else
    printf '%s' "$payload" | python3 -c '
import json,sys
try:
  d=json.load(sys.stdin); ti=d.get("tool_input",{})
  print(ti.get("file_path") or ti.get("notebook_path") or "")
except Exception:
  pass
' 2>/dev/null
  fi
}

target="$(extract_path)"
[[ -z "$target" ]] && exit 0

rel="${target#"$PROJECT_DIR"/}"

# 메타/문서/설정 경로는 항상 통과
case "$rel" in
  artifacts/*|docs/*|templates/*|.claude/*|.github/*|scripts/*|tests/*) exit 0 ;;
  *.md|*.json|*.yml|*.yaml|*.toml|*.gitignore|*.gitattributes|README*|LICENSE*|CHANGELOG*) exit 0 ;;
  CLAUDE.md) exit 0 ;;
esac

# 활성 feature 탐지 (가장 최근 수정된 artifacts/<slug>/)
if [[ ! -d "$ART_DIR" ]]; then
  echo "[prd-gate] artifacts/ 가 없습니다. /plan <feature-slug> 으로 시작하세요." >&2
  exit 2
fi

latest="$(find "$ART_DIR" -maxdepth 1 -mindepth 1 -type d -not -name '.*' -print0 2>/dev/null \
  | xargs -0 ls -dt 2>/dev/null | head -n 1 || true)"

if [[ -z "${latest:-}" ]]; then
  echo "[prd-gate] 활성 feature 가 없습니다. /plan <feature-slug> 으로 시작하세요." >&2
  exit 2
fi

if [[ ! -f "$latest/prd.md" ]]; then
  slug="$(basename "$latest")"
  echo "[prd-gate] '$slug' 에 prd.md 가 없습니다. 코드 작성 전 /prd 를 먼저 실행하세요." >&2
  exit 2
fi

exit 0
