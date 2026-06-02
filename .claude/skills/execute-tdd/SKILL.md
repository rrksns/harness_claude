---
name: execute-tdd
description: PRD 작성 후 코드 구현 단계에서 활성화. 키워드 - 구현, implement, 코딩 시작, TDD, 만들어줘, 작성해줘. PRD 의 테스트 목록을 RED→GREEN→IMPROVE 사이클로 처리.
---

# execute-tdd

PRD 를 TDD 로 구현할 때 사용한다.

## 활성화 조건
- 키워드: "구현", "implement", "코딩", "만들어줘", "TDD"
- 또는 활성 feature 에 prd.md 가 있지만 execute.md 가 비어있거나 stale 일 때

## 동작
1. prd.md 존재 확인 (없으면 prd-gate hook 이 차단).
2. `/execute` 실행 → executor 에이전트가 다음 사이클 반복:
   1. **RED**: PRD 테스트 목록의 다음 항목 → 실패 테스트 작성.
   2. **GREEN**: 최소 코드로 통과.
   3. **IMPROVE**: 리팩터링.
   4. conventional commit.
3. 각 사이클 의사결정을 execute.md 에 append.
4. 테스트 목록 소진 시 [[verify-evidence]] 로 연결.

## 금지
- 한 사이클에 여러 테스트 통과 묶기.
- "should work / probably works" 같은 추측 (verify-evidence 에서 차단됨).
