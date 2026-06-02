---
name: fix-loop
description: verify 가 red 일 때 활성화. 키워드 - 실패, fail, red, 수정해줘, fix, 고쳐줘. root cause 식별 후 최소 패치, 자동 재verify 루프 (최대 3회).
---

# fix-loop

verify red 를 green 으로 바꾸는 자동 루프.

## 활성화 조건
- verify.md 가 red 로 종료됨
- 키워드: "실패", "fail", "red", "수정", "fix", "고쳐"
- StopFailure hook 트리거

## 동작
1. `/fix` 실행 → fixer 에이전트:
   1. verify.md 의 실패 출력 **그대로 읽기** (추측 금지).
   2. root cause 1-3 줄로 명세.
   3. 최소 패치.
   4. fix.md 에 기록.
2. 자동 `/verify` 재실행.
3. 종료 조건:
   - green → "resolved" 마커 + 커밋.
   - red, 시도 < 3 → 다시 1번부터.
   - red, 시도 = 3 → escalate.sh 가 fix.md 에 escalation 기록, 사용자 호출.

## 금지
- 에러 메시지를 안 읽고 "흔한 fix" 적용.
- 한 시도에 여러 root cause 묶기 (시도당 하나).
- 무한 루프 (loop_until_green.sh 가 3회로 캡).
