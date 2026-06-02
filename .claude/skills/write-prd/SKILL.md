---
name: write-prd
description: plan 이 승인된 후 테스트 가능한 PRD 가 필요할 때 활성화. 키워드 - prd, 요구사항, 수용 기준, acceptance criteria, 테스트 목록, 무엇을 만들지.
---

# write-prd

plan 을 **테스트 가능한** 요구사항으로 변환할 때 사용한다.

## 활성화 조건
- 키워드: "prd", "요구사항", "수용 기준", "acceptance criteria", "테스트 목록"
- 또는 활성 feature 에 plan.md 는 있지만 prd.md 가 없는 상태에서 구현 요청

## 동작
1. plan.md 존재 확인. 없으면 [[plan-feature]] 로 되돌림.
2. `/prd` 실행 → prd-writer 에이전트가 다음을 채움:
   - 사용자 가치
   - FR / NFR
   - 수용 기준 (Given-When-Then)
   - 테스트 목록 (각 수용 기준 ↔ 테스트 매핑)
3. 작성 후 [[execute-tdd]] 로 연결.

## 금지
- 수용 기준 없는 PRD.
- "수동 검증" 으로만 채워진 테스트 목록 (verify 가 무의미해짐).
