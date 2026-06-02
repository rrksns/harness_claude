---
description: scripts/run_verify.sh 를 실행하고 결과를 verify.md 에 기록.
argument-hint: (없음, 활성 feature 자동 감지)
---

# /verify

5단계 워크플로우의 4단계. **Evidence-Based 검증의 단일 진입점**.

## 절차
1. 활성 feature 탐지.
2. **verifier** 에이전트에 위임:
   1. `scripts/run_verify.sh` 실행 (typecheck → lint → test → build 순).
   2. 각 단계의 stdout/stderr 와 exit code 를 그대로 캡처.
   3. `templates/verify-report.template.md` 기반으로 `artifacts/<slug>/verify.md` 작성:
      - 실행 명령
      - 각 단계 결과 (PASS / FAIL + 실패 시 마지막 30 줄)
      - 종합 판정 (`green` / `red`)
3. **green**: 사용자에게 보고, 작업 완료. (다음 feature 로 이동 가능)
4. **red**: `/fix` 자동 실행 (`scripts/loop_until_green.sh` 가 최대 3 회 반복).

## 산출물
- `artifacts/<slug>/verify.md`

## 다음 단계
- green → 완료 또는 다음 feature
- red → `/fix`

## 금지 (Evidence-Based)
- `run_verify.sh` 출력 없이 "통과" 선언. **verifier 만이 green 을 선언할 권한**을 가진다.
- 한 단계만 실행하고 통과 선언 (예: typecheck 만 보고 끝내기).
- 출력 요약만 기록하고 원문 누락 (실패 시 마지막 30 줄은 반드시 포함).
