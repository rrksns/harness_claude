---
description: 활성 feature 의 plan 을 테스트 가능한 PRD 로 변환.
argument-hint: (없음, 활성 feature 자동 감지)
---

# /prd

5단계 워크플로우의 2단계. plan 을 **테스트 가능한** 요구사항으로 변환한다.

## 절차
1. 활성 feature 탐지 (`artifacts/` 최신 폴더).
2. `plan.md` 존재 확인. 없으면 `/plan` 먼저 실행하도록 안내.
3. **prd-writer** 에이전트에 위임:
   - 사용자 가치 (한 줄)
   - 기능 요구사항 (FR-1, FR-2, ...)
   - 비기능 요구사항 (NFR-1, ...)
   - **수용 기준** (Given-When-Then 형식, 모든 FR 에 대해 최소 1개)
   - **테스트 목록** (각 수용 기준이 어떤 테스트로 검증되는지)
   - Out of Scope
4. `templates/prd.template.md` 기반으로 `artifacts/<slug>/prd.md` 작성.

## 산출물
- `artifacts/<slug>/prd.md`

## 다음 단계
- `/execute` — TDD 로 구현 시작.

## 금지
- 수용 기준 없는 PRD (prd-writer 가 거부).
- 테스트 목록 없는 PRD (전부 "수동 검증" 으로 표시되면 verify 단계가 무의미).
