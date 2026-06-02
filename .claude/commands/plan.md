---
description: 새 feature 기획. artifacts/<slug>/plan.md 작성.
argument-hint: <feature-slug>
---

# /plan

5단계 워크플로우의 1단계. 새 기능을 기획하고 대안을 비교한다.

## 인자
`$ARGUMENTS` — feature slug (kebab-case, 예: `user-login`, `payment-flow`).

slug 가 비어있으면 사용자에게 한 줄로 묻는다.

## 절차
1. slug 유효성 검사 (소문자 + 숫자 + `-` 만).
2. `scripts/new_feature.sh <slug>` 를 호출해 `artifacts/<slug>/` 스캐폴딩.
3. **planner** 에이전트에 위임:
   - 요구사항 1-2 문단으로 정리
   - 대안 최소 2개 + 트레이드오프
   - 추천안 + 근거
   - 비범위(Out of Scope)
4. `templates/plan.template.md` 기반으로 `artifacts/<slug>/plan.md` 작성.
5. 사용자에게 검토 요청. 승인 시 `/prd` 안내.

## 산출물
- `artifacts/<slug>/plan.md`

## 다음 단계
- `/prd` — 승인된 plan 을 테스트 가능한 PRD 로 변환.

## 금지
- plan 없이 `/prd` `/execute` 로 건너뛰기.
- 한 feature 폴더에 여러 plan 누적 (한 폴더 = 한 feature).
