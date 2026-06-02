#!/usr/bin/env bash
# Stop 훅. execute/fix 단계 종료 시 verify 미실행을 사용자에게 안내한다 (자동 실행은 하지 않음).
set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
ART_DIR="$PROJECT_DIR/artifacts"

[[ ! -d "$ART_DIR" ]] && exit 0

latest="$(find "$ART_DIR" -maxdepth 1 -mindepth 1 -type d -not -name '.*' -print0 2>/dev/null \
  | xargs -0 ls -dt 2>/dev/null | head -n 1 || true)"
[[ -z "${latest:-}" ]] && exit 0

slug="$(basename "$latest")"
exe="$latest/execute.md"
fix="$latest/fix.md"
ver="$latest/verify.md"

# execute 또는 fix 가 verify 보다 최근이면 verify 가 필요한 상태
needs_verify=0
if [[ -f "$exe" ]]; then
  if [[ ! -f "$ver" ]] || [[ "$exe" -nt "$ver" ]]; then needs_verify=1; fi
fi
if [[ -f "$fix" ]]; then
  if [[ ! -f "$ver" ]] || [[ "$fix" -nt "$ver" ]]; then needs_verify=1; fi
fi

if [[ "$needs_verify" -eq 1 ]]; then
  echo "[auto-verify] '$slug' 에 verify 가 필요합니다. 다음 응답에서 /verify 를 실행하세요."
fi

exit 0
