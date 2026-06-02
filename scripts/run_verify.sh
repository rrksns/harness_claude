#!/usr/bin/env bash
# 통합 검증 진입점. typecheck → lint → test → build 순으로 실행.
# 본 저장소(self-host) 는 hook 단위 테스트 + shellcheck 만 실행한다.
# 새 프로젝트는 아래 'PROJECT STACK' 섹션의 주석을 풀어 자기 stack 명령을 활성화한다.
set -uo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cd "$PROJECT_DIR"

ok=1
run_step() {
  local name="$1"; shift
  echo ""
  echo "=== [$name] $* ==="
  if "$@"; then
    echo "[$name] PASS"
  else
    local rc=$?
    echo "[$name] FAIL (exit $rc)"
    ok=0
  fi
}

# -------- harness_claude self-host 검증 --------
if [[ -f "$PROJECT_DIR/tests/hook_tests/run_all.sh" ]]; then
  run_step "hook-tests" bash "$PROJECT_DIR/tests/hook_tests/run_all.sh"
else
  echo "[hook-tests] skipped (tests/hook_tests/run_all.sh 없음, G 단계에서 추가됨)"
fi

if command -v shellcheck >/dev/null 2>&1; then
  files=()
  for f in "$PROJECT_DIR"/.claude/hooks/*.sh "$PROJECT_DIR"/scripts/*.sh; do
    [[ -f "$f" ]] && files+=("$f")
  done
  if [[ ${#files[@]} -gt 0 ]]; then
    run_step "shellcheck" shellcheck "${files[@]}"
  fi
else
  echo "[shellcheck] skipped (not installed — brew install shellcheck 권장)"
fi

# -------- PROJECT STACK (새 프로젝트는 주석 해제 + 명령 교체) --------
# run_step "typecheck" pnpm typecheck
# run_step "lint"      pnpm lint
# run_step "test"      pnpm test
# run_step "build"     pnpm build

echo ""
if [[ "$ok" -eq 1 ]]; then
  echo "=== green: 모든 단계 통과 ==="
  exit 0
else
  echo "=== red: 하나 이상 실패 ==="
  exit 1
fi
