#!/usr/bin/env bash
# PreToolUse(Bash) 훅. settings.json deny 목록을 보완해 위험 명령을 추가 차단한다.
set -euo pipefail

# stdin으로 들어온 도구 입력 JSON에서 command 필드만 추출.
# jq가 없을 수도 있으니 python3 fallback.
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

block() {
  echo "[block-dangerous] $1" >&2
  exit 2
}

# settings.json의 deny와 겹치지만 ': :' 형태 변형, 변수 치환 등을 더 넓게 차단
case "$cmd" in
  *"rm -rf /"*)            block "rm -rf / 변형 차단" ;;
  *"rm -rf ~"*)            block "rm -rf ~ 변형 차단" ;;
  *"rm -rf .*"*|*"rm -rf .git"*) block ".git 또는 dotfile 일괄 삭제 차단" ;;
  *"git push"*"--force"*)  block "force push 차단" ;;
  *"git push -f"*)         block "force push (-f) 차단" ;;
  *"--no-verify"*)         block "--no-verify (hook 스킵) 차단" ;;
  *"--no-gpg-sign"*)       block "--no-gpg-sign 차단" ;;
  *"curl"*"| sh"*|*"curl"*"|sh"*) block "원격 스크립트 실행 (curl|sh) 차단" ;;
  *"wget"*"| sh"*|*"wget"*"|sh"*) block "원격 스크립트 실행 (wget|sh) 차단" ;;
  *"sudo "*)               block "sudo 차단 (대화형 권한 상승 금지)" ;;
esac

exit 0
