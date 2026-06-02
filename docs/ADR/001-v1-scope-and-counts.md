# ADR-001: v1 의 에이전트·스킬 수와 범위

> 상태: 채택
> 결정일: 2026-06-02 | 작성자: seol

## 컨텍스트
v1 스캐폴딩 단계에서 초기 플랜(`plans/elegant-strolling-metcalfe.md`)은 6 agents / 9 skills 를 제안했다. 실제 구현 직전 자산 점검 결과 다음 두 가지 사실이 드러났다.

1. user-scope 에 이미 80+ 개의 일반 목적 스킬이 존재 (`dispatching-parallel-agents`, `team-orchestrator`, `subagent-driven-development`, `test-driven-development` 등). 본 프레임워크가 같은 영역의 기능을 자체적으로 또 만들면 중복.
2. 본 저장소는 다른 프로젝트가 가져갈 GitHub Template Repository 이다. user-scope 스킬에 의존하면 다른 사용자에게 portable 하지 않다.

이 두 조건 사이의 균형이 필요했다.

## 결정
v1 은 **자급자족 원칙** 을 유지하되 다음과 같이 범위를 줄인다.

- **Agents: 6 → 5** (parallel-coordinator 를 v2 로 미룸)
- **Skills: 9 → 5** (워크플로우 트리거 5개만 유지, 보조 4개는 hook 으로 흡수 또는 v2)
- **단계: 10 → 7** (보조 스킬 단계 삭제, 통합)
- **외부 의존: 0** (claude-forge, bkit 어느 것에도 의존하지 않음)

5 agents = 5 stages (planner / prd-writer / executor / verifier / fixer). 5 skills = 같은 5 stage 의 자연어 트리거 (plan-feature / write-prd / execute-tdd / verify-evidence / fix-loop).

## 근거
- **옵션 A — 원안대로 9 skills** : 채택 안 함. 보조 4개 (parallel-fanout, evidence-gate, feature-scaffold, hook-doctor) 의 기능 중 일부는 hook 으로 더 자연스럽게 표현됨. 예: evidence-gate 의 "verify 없이 완료 선언 차단" 은 `verify-suggest.sh` + `auto-verify.sh` 가 이미 처리.
- **옵션 B — user-scope 스킬 재사용** : 채택 안 함. Template 사용자에게 portable 하지 않다.
- **옵션 C (채택) — 자급자족 + 미니멀 범위** : v1 은 작게, 확장은 v2 에서.

## 결과
- 긍정: 학습 곡선이 짧고, 다른 사용자가 가져가도 의존성 0. 한 commit 단위로 변경이 작아 dogfooding 시 회전이 빠르다.
- 부정: parallel 작업이 필요할 때 사용자가 직접 user-scope 의 `dispatching-parallel-agents` 또는 `team-orchestrator` 를 호출해야 한다. 본 프레임워크는 안내하지 않는다.
- 후속 작업: v2 에서 parallel-coordinator + 자동 fan-out 트리거 스킬을 추가할지 검토.

## 참고
- 관련 ADR: 없음 (첫 번째 ADR)
- 외부 자료: `~/.claude/plans/elegant-strolling-metcalfe.md` (원안 플랜)
