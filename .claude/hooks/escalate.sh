#!/usr/bin/env bash
# StopFailure 훅. verify-fix 루프 실패 또는 hook 실패 시 사용자에게 escalation 한다.
set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
ART_DIR="$PROJECT_DIR/artifacts"

echo "[escalate] hook 또는 워크플로우 단계가 실패했습니다. 사용자 개입이 필요합니다."

[[ ! -d "$ART_DIR" ]] && exit 0

latest="$(find "$ART_DIR" -maxdepth 1 -mindepth 1 -type d -not -name '.*' -print0 2>/dev/null \
  | xargs -0 ls -dt 2>/dev/null | head -n 1 || true)"
[[ -z "${latest:-}" ]] && exit 0

slug="$(basename "$latest")"
fix="$latest/fix.md"

# fix.md 에 escalation 마커 한 줄 append (이미 있으면 skip)
if [[ -f "$fix" ]] && ! grep -q '^## escalation' "$fix" 2>/dev/null; then
  {
    echo ""
    echo "## escalation"
    echo "- timestamp: $(date '+%Y-%m-%d %H:%M:%S %Z')"
    echo "- feature: $slug"
    echo "- 자동 루프가 완료되지 못했습니다. 사용자 검토 필요."
  } >> "$fix"
  echo "[escalate] '$fix' 에 escalation 기록을 추가했습니다."
fi

exit 0
