#!/usr/bin/env bash
# verify-fix 루프 카운터 관리. 실제 /fix 호출은 LLM(에이전트) 측이 담당.
# 본 스크립트는 run_verify.sh 한 번 실행하고 green/red + 시도 카운트만 보고한다.
# 시도가 3을 넘으면 escalate exit code (2) 로 사용자 개입을 요구.
set -uo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"

slug="${1:-}"
if [[ -z "$slug" ]]; then
  slug="$(find "$PROJECT_DIR/artifacts" -maxdepth 1 -mindepth 1 -type d -not -name '.*' -print0 2>/dev/null \
    | xargs -0 ls -dt 2>/dev/null | head -n 1 | xargs -I{} basename {} 2>/dev/null || true)"
fi
if [[ -z "$slug" ]]; then
  echo "[loop] 활성 feature 가 없습니다. /plan 으로 시작하세요." >&2
  exit 2
fi

feature_dir="$PROJECT_DIR/artifacts/$slug"
if [[ ! -d "$feature_dir" ]]; then
  echo "[loop] '$slug' 폴더가 없습니다: $feature_dir" >&2
  exit 2
fi

attempts_file="$feature_dir/.fix-attempts"
attempts=0
[[ -f "$attempts_file" ]] && attempts="$(cat "$attempts_file" 2>/dev/null || echo 0)"

bash "$PROJECT_DIR/scripts/run_verify.sh"
rc=$?

if [[ "$rc" -eq 0 ]]; then
  rm -f "$attempts_file"
  echo "[loop] '$slug' green. 카운터 초기화."
  exit 0
fi

attempts=$((attempts + 1))
echo "$attempts" > "$attempts_file"

if [[ "$attempts" -ge 3 ]]; then
  echo "[loop] '$slug' 3회 시도 후에도 red. escalation 필요. fix.md 검토 권장." >&2
  exit 2
fi

echo "[loop] '$slug' red. 시도 $attempts/3. 다음으로 /fix 를 호출하세요." >&2
exit 1
