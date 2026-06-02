#!/usr/bin/env bash
# PreToolUse(Bash) 훅. git commit 직전 문서 동기화 미점검을 소프트 리마인더로 알린다.
set -euo pipefail

payload="$(cat || true)"

extract_cmd() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$payload" | jq -r '.tool_input.command // empty' 2>/dev/null
  else
    printf '%s' "$payload" | python3 -c '
import json,sys
try:
  d=json.load(sys.stdin)
  print(d.get("tool_input",{}).get("command",""))
except Exception:
  pass
' 2>/dev/null
  fi
}

cmd="$(extract_cmd)"
[[ -z "$cmd" ]] && exit 0

# git commit 명령이 아니면 통과 (git commit-tree, git commit --amend 등은 모두 매치)
if ! printf '%s' "$cmd" | grep -qE '(^|[[:space:];&|])git[[:space:]]+commit\b'; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0

# git repo가 아니거나 git 명령 실패 시 조용히 통과 (커밋 자체가 실패할 것)
staged="$(git diff --cached --name-only 2>/dev/null || true)"
[[ -z "$staged" ]] && exit 0

docs_changed="$(printf '%s\n' "$staged" | grep -E '^(README\.md|CLAUDE\.md|docs/)' || true)"
code_changed="$(printf '%s\n' "$staged" | grep -vE '^(README\.md|CLAUDE\.md|docs/)' || true)"

# 코드/설정 변경 있는데 문서 staged가 없을 때만 리마인더
if [[ -n "$code_changed" && -z "$docs_changed" ]]; then
  msg=$(cat <<EOF
⚠️ 커밋 전 문서 동기화 점검 (soft reminder)

staged된 코드/설정 변경:
$code_changed

staged된 문서: (없음)

다음을 확인하고 필요하면 같은 commit에 포함하세요.
  • README.md — 사용법/명령어/기능 변경 반영?
  • CLAUDE.md — workflow/tech stack/디렉토리 맵 변경 반영?
  • docs/ARCHITECTURE.md — 구조·모듈·데이터 흐름 변경 반영?
  • docs/adr/ — 의미있는 설계 결정이면 새 ADR 필요?

문서 업데이트가 불필요하면 그대로 진행해도 됩니다. 차단하지 않습니다.
EOF
)
  if command -v jq >/dev/null 2>&1; then
    jq -nc --arg msg "$msg" '{
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        additionalContext: $msg
      }
    }'
  else
    # jq 없으면 stderr로 안내만 출력 (Claude 컨텍스트엔 안 들어가지만 터미널엔 표시)
    printf '%s\n' "$msg" >&2
  fi
fi

exit 0
