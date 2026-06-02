#!/usr/bin/env bash
# PostToolUse(Write|Edit) 훅. 코드 수정 후 verify.md 가 stale 이면 /verify 실행을 안내한다.
set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
ART_DIR="$PROJECT_DIR/artifacts"

payload="$(cat || true)"
[[ -z "$payload" ]] && exit 0

extract_path() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$payload" | jq -r '.tool_input.file_path // empty' 2>/dev/null
  else
    printf '%s' "$payload" | python3 -c '
import json,sys
try:
  d=json.load(sys.stdin)
  print(d.get("tool_input",{}).get("file_path",""))
except Exception:
  pass
' 2>/dev/null
  fi
}

target="$(extract_path)"
[[ -z "$target" ]] && exit 0

rel="${target#"$PROJECT_DIR"/}"

# 본 프레임워크 메타 파일은 검증 권유 대상 외
case "$rel" in
  artifacts/*|docs/*|templates/*|.claude/*|.github/*|tests/*) exit 0 ;;
  *.md|*.json|*.yml|*.yaml|*.toml|*.gitignore|README*|LICENSE*|CLAUDE.md) exit 0 ;;
esac

# 활성 feature 의 verify.md 가 비어있거나 source 파일보다 오래되었으면 안내
if [[ ! -d "$ART_DIR" ]]; then exit 0; fi

latest="$(find "$ART_DIR" -maxdepth 1 -mindepth 1 -type d -not -name '.*' -print0 2>/dev/null \
  | xargs -0 ls -dt 2>/dev/null | head -n 1 || true)"
[[ -z "${latest:-}" ]] && exit 0

vfile="$latest/verify.md"
if [[ ! -f "$vfile" ]] || [[ "$target" -nt "$vfile" ]]; then
  slug="$(basename "$latest")"
  echo "[verify-suggest] '$slug' 의 verify.md 가 변경된 코드를 반영하지 못합니다. /verify 실행을 권장합니다."
fi

exit 0
