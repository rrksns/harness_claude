---
description: verify red 원인 분석 + 최소 패치 + 재verify.
argument-hint: (없음, 활성 feature 자동 감지)
---

# /fix

5단계 워크플로우의 5단계. verify 가 red 일 때 호출된다.

## 절차
1. 활성 feature 의 `verify.md` 가 red 인지 확인. green 이면 종료.
2. **fixer** 에이전트에 위임:
   1. `verify.md` 의 실패 출력을 읽고 **root cause** 1-3 줄로 명세.
   2. 최소 변경으로 패치 (불필요한 리팩터링 금지).
   3. 결정·패치 내용을 `artifacts/<slug>/fix.md` 에 append.
3. 자동으로 `/verify` 재실행.
4. 다음 중 하나로 종료:
   - **green**: 완료. fix.md 끝에 "resolved" 마커 + 해시.
   - **red, 시도 < 3**: 다시 `/fix` (loop_until_green.sh 가 관리).
   - **red, 시도 = 3**: escalate.sh 가 fix.md 에 escalation 기록, 사용자 개입 요청.

## 산출물
- `artifacts/<slug>/fix.md` (시도별 root cause + 패치 요약 누적)

## 다음 단계
- green → 완료
- 3회 escalation → 사용자 검토

## 금지
- 에러 메시지 읽지 않고 "흔한 패턴" 으로 추측해서 패치.
- 동시에 여러 파일·여러 원인을 한 패치에 묶기 (시도당 하나의 root cause).
- root cause 명세 없이 코드만 수정.
