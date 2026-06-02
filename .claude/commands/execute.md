---
description: PRD 의 테스트 목록을 따라 TDD 로 구현.
argument-hint: (없음, 활성 feature 자동 감지)
---

# /execute

5단계 워크플로우의 3단계. PRD 를 코드로 구현한다.

## 절차
1. 활성 feature 탐지 + `prd.md` 존재 확인 (없으면 차단됨 — prd-gate hook).
2. **executor** 에이전트에 위임. 다음 사이클을 반복:
   1. **RED**: PRD 의 테스트 목록에서 다음 항목을 골라 실패 테스트 작성.
   2. **GREEN**: 최소 코드로 통과시킴.
   3. **IMPROVE**: 리팩터링.
   4. 작은 단위로 커밋 (conventional commit).
3. 각 사이클의 의사결정·블로커를 `artifacts/<slug>/execute.md` 에 추가 (append-only).
4. 모든 테스트 항목 소진 시 사용자에게 보고 후 `/verify` 안내.

## 산출물
- `artifacts/<slug>/execute.md` (TDD 사이클 로그)
- 실제 소스 코드 + 테스트 코드 (프로젝트 경로)

## 다음 단계
- `/verify` — 통합 검증 실행.

## 금지
- 테스트 없이 구현 (PRD 의 테스트 목록을 우회).
- 한 사이클에 여러 테스트 묶음 통과 (작게, 한 번에 하나).
- "should work" 식 추측성 완료 선언.
