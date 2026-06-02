#!/usr/bin/env bash
# 6개 hook 의 단위 테스트 통합 러너. 임시 PROJECT_DIR 을 만들어 독립 환경에서 실행.
set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
HOOKS_DIR="$ROOT_DIR/.claude/hooks"

PASS=0
FAIL=0

assert_exit() {
  local name="$1" expected_rc="$2" actual_rc="$3"
  if [[ "$expected_rc" -eq "$actual_rc" ]]; then
    PASS=$((PASS+1))
    echo "  PASS: $name (exit=$actual_rc)"
  else
    FAIL=$((FAIL+1))
    echo "  FAIL: $name (expected exit=$expected_rc, got $actual_rc)"
  fi
}

assert_contains() {
  local name="$1" needle="$2" haystack="$3"
  if echo "$haystack" | grep -qF -- "$needle"; then
    PASS=$((PASS+1))
    echo "  PASS: $name (found '$needle')"
  else
    FAIL=$((FAIL+1))
    echo "  FAIL: $name (missing '$needle' in output)"
  fi
}

# 임시 PROJECT_DIR 셋업
make_sandbox() {
  local d
  d="$(mktemp -d -t harness-hooktest.XXXXXX)"
  mkdir -p "$d/artifacts" "$d/.claude/hooks"
  # 실제 hook 들을 sandbox 에 심볼릭 링크로 노출 (스크립트가 $CLAUDE_PROJECT_DIR 기준으로 동작)
  for f in "$HOOKS_DIR"/*.sh; do
    ln -s "$f" "$d/.claude/hooks/$(basename "$f")"
  done
  echo "$d"
}

# ---------- welcome.sh ----------
echo "[welcome.sh]"
SB="$(make_sandbox)"
out="$(CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/welcome.sh" 2>&1)"; rc=$?
assert_exit "empty artifacts → exit 0" 0 "$rc"
assert_contains "empty artifacts → 'no active feature' 안내" "no active feature" "$out"

mkdir -p "$SB/artifacts/foo-feat"
touch "$SB/artifacts/foo-feat/plan.md" "$SB/artifacts/foo-feat/prd.md"
out="$(CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/welcome.sh" 2>&1)"; rc=$?
assert_exit "with active feature → exit 0" 0 "$rc"
assert_contains "active feature 슬러그 표시" "foo-feat" "$out"
assert_contains "stages done 에 plan,prd" "plan,prd" "$out"
rm -rf "$SB"

# ---------- block-dangerous.sh ----------
echo "[block-dangerous.sh]"
SB="$(make_sandbox)"
out="$(echo '{"tool_input":{"command":"ls -la"}}' | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/block-dangerous.sh" 2>&1)"; rc=$?
assert_exit "benign 'ls -la' → exit 0" 0 "$rc"

out="$(echo '{"tool_input":{"command":"rm -rf /"}}' | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/block-dangerous.sh" 2>&1)"; rc=$?
assert_exit "'rm -rf /' → exit 2" 2 "$rc"
assert_contains "차단 메시지 출력" "block-dangerous" "$out"

out="$(echo '{"tool_input":{"command":"git push --force origin main"}}' | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/block-dangerous.sh" 2>&1)"; rc=$?
assert_exit "force push → exit 2" 2 "$rc"

out="$(echo '{"tool_input":{"command":"git commit --no-verify -m x"}}' | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/block-dangerous.sh" 2>&1)"; rc=$?
assert_exit "--no-verify → exit 2" 2 "$rc"
rm -rf "$SB"

# ---------- prd-gate.sh ----------
echo "[prd-gate.sh]"
SB="$(make_sandbox)"

# 메타 파일은 항상 통과
out="$(echo "{\"tool_input\":{\"file_path\":\"$SB/CLAUDE.md\"}}" | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/prd-gate.sh" 2>&1)"; rc=$?
assert_exit "CLAUDE.md 작성 → exit 0" 0 "$rc"

out="$(echo "{\"tool_input\":{\"file_path\":\"$SB/.claude/foo.json\"}}" | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/prd-gate.sh" 2>&1)"; rc=$?
assert_exit ".claude/ 경로 → exit 0" 0 "$rc"

# 활성 feature 없으면 소스 차단
out="$(echo "{\"tool_input\":{\"file_path\":\"$SB/src/foo.ts\"}}" | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/prd-gate.sh" 2>&1)"; rc=$?
assert_exit "활성 feature 없음 + 소스 → exit 2" 2 "$rc"
assert_contains "차단 메시지 출력" "prd-gate" "$out"

# 활성 feature 만들고 prd.md 없으면 차단
mkdir -p "$SB/artifacts/foo-feat"
touch "$SB/artifacts/foo-feat/plan.md"
out="$(echo "{\"tool_input\":{\"file_path\":\"$SB/src/foo.ts\"}}" | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/prd-gate.sh" 2>&1)"; rc=$?
assert_exit "prd.md 없음 + 소스 → exit 2" 2 "$rc"

# prd.md 추가하면 통과
touch "$SB/artifacts/foo-feat/prd.md"
out="$(echo "{\"tool_input\":{\"file_path\":\"$SB/src/foo.ts\"}}" | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/prd-gate.sh" 2>&1)"; rc=$?
assert_exit "prd.md 있음 + 소스 → exit 0" 0 "$rc"
rm -rf "$SB"

# ---------- verify-suggest.sh ----------
echo "[verify-suggest.sh]"
SB="$(make_sandbox)"
mkdir -p "$SB/artifacts/foo-feat" "$SB/src"
touch "$SB/artifacts/foo-feat/plan.md" "$SB/artifacts/foo-feat/prd.md"

# 메타 파일은 침묵
out="$(echo "{\"tool_input\":{\"file_path\":\"$SB/README.md\"}}" | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/verify-suggest.sh" 2>&1)"; rc=$?
assert_exit "README.md 수정 → exit 0" 0 "$rc"
if [[ -z "$out" ]]; then
  PASS=$((PASS+1)); echo "  PASS: 메타 파일은 메시지 침묵"
else
  FAIL=$((FAIL+1)); echo "  FAIL: 메타 파일인데 메시지 출력됨: $out"
fi

# 소스 파일 + verify.md 없음 → 안내 메시지
touch "$SB/src/foo.ts"
out="$(echo "{\"tool_input\":{\"file_path\":\"$SB/src/foo.ts\"}}" | CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/verify-suggest.sh" 2>&1)"; rc=$?
assert_exit "소스 수정 + verify 없음 → exit 0" 0 "$rc"
assert_contains "/verify 권장 메시지" "verify-suggest" "$out"
rm -rf "$SB"

# ---------- auto-verify.sh ----------
echo "[auto-verify.sh]"
SB="$(make_sandbox)"

# 빈 artifacts → 침묵
out="$(CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/auto-verify.sh" 2>&1)"; rc=$?
assert_exit "빈 artifacts → exit 0" 0 "$rc"

# execute.md 있고 verify.md 없음 → 안내
mkdir -p "$SB/artifacts/foo-feat"
touch "$SB/artifacts/foo-feat/execute.md"
out="$(CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/auto-verify.sh" 2>&1)"; rc=$?
assert_exit "execute > verify → exit 0" 0 "$rc"
assert_contains "verify 필요 안내" "auto-verify" "$out"
rm -rf "$SB"

# ---------- escalate.sh ----------
echo "[escalate.sh]"
SB="$(make_sandbox)"
mkdir -p "$SB/artifacts/foo-feat"
cat > "$SB/artifacts/foo-feat/fix.md" <<'EOF'
# fix log
## 시도 1
- root cause: test
EOF

out="$(CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/escalate.sh" 2>&1)"; rc=$?
assert_exit "정상 종료 → exit 0" 0 "$rc"
assert_contains "escalation 메시지" "escalate" "$out"
if grep -q '^## escalation' "$SB/artifacts/foo-feat/fix.md"; then
  PASS=$((PASS+1)); echo "  PASS: fix.md 에 escalation 섹션 append"
else
  FAIL=$((FAIL+1)); echo "  FAIL: fix.md 에 escalation 섹션 없음"
fi

# 두 번째 호출은 중복 append 안 함
CLAUDE_PROJECT_DIR="$SB" bash "$HOOKS_DIR/escalate.sh" >/dev/null 2>&1
count="$(grep -c '^## escalation' "$SB/artifacts/foo-feat/fix.md")"
if [[ "$count" -eq 1 ]]; then
  PASS=$((PASS+1)); echo "  PASS: 중복 호출 시 idempotent"
else
  FAIL=$((FAIL+1)); echo "  FAIL: escalation 섹션이 $count 회 (1회여야 함)"
fi
rm -rf "$SB"

# ---------- 결과 ----------
echo ""
echo "========================================="
echo "PASS=$PASS FAIL=$FAIL"
echo "========================================="

if [[ "$FAIL" -gt 0 ]]; then
  exit 1
fi
exit 0
