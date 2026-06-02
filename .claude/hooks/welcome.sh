#!/usr/bin/env bash
# SessionStart 훅. 활성 feature와 5단계 진행 상황을 안내한다.
set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
ART_DIR="$PROJECT_DIR/artifacts"

echo "harness_claude session ready."
echo "workflow: /plan -> /prd -> /execute -> /verify -> /fix"

if [[ ! -d "$ART_DIR" ]]; then
  echo "no artifacts/ yet. start with /plan <feature-slug>."
  exit 0
fi

# 가장 최근 수정된 feature 폴더를 활성으로 간주
latest="$(find "$ART_DIR" -maxdepth 1 -mindepth 1 -type d -not -name '.*' -print0 2>/dev/null \
  | xargs -0 ls -dt 2>/dev/null | head -n 1 || true)"

if [[ -z "${latest:-}" ]]; then
  echo "no active feature. start with /plan <feature-slug>."
  exit 0
fi

slug="$(basename "$latest")"
stages=()
[[ -f "$latest/plan.md"    ]] && stages+=("plan")
[[ -f "$latest/prd.md"     ]] && stages+=("prd")
[[ -f "$latest/execute.md" ]] && stages+=("execute")
[[ -f "$latest/verify.md"  ]] && stages+=("verify")
[[ -f "$latest/fix.md"     ]] && stages+=("fix")

if [[ ${#stages[@]} -eq 0 ]]; then
  echo "active feature: $slug (no stage artifact yet)"
else
  printf 'active feature: %s | stages done: %s\n' "$slug" "$(IFS=,; echo "${stages[*]}")"
fi
