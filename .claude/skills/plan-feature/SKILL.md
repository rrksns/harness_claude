---
name: plan-feature
description: 사용자가 새 기능을 시작하려는 의도를 보일 때 활성화. 키워드 - 새 기능, 새 feature, 기획, plan, feature start, 프로젝트 시작, 처음부터, 시작하자.
---

# plan-feature

새 작업을 시작하려는 의도가 감지되면 `/plan <feature-slug>` 사용을 안내한다.

## 활성화 조건
- 키워드: "새 기능", "기획", "plan", "feature start", "프로젝트 시작", "처음부터"
- 또는 활성 feature 가 없는 상태에서 코드 변경 요청이 들어옴

## 동작
1. 적절한 `<feature-slug>` 를 사용자와 합의 (kebab-case).
2. `/plan <slug>` 실행을 안내하거나 직접 호출.
3. plan.md 작성 후 사용자 검토를 기다린다.
4. 승인되면 [[write-prd]] 로 자연스럽게 연결한다.

## 금지
- plan 없이 곧장 코드 작성 시도.
- 활성 feature 가 이미 있는데 새 폴더 만들기 (먼저 사용자에게 확인).
