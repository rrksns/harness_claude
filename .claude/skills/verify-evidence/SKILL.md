---
name: verify-evidence
description: 구현 후 또는 fix 후 검증이 필요할 때 활성화. 키워드 - 검증, verify, 테스트 통과, 통과했어?, 빌드 됐어?, 끝났어?. Evidence-Based 원칙 강제.
---

# verify-evidence

**검증 없이 "완료" 선언을 차단하는 게이트 스킬**.

## 활성화 조건
- 키워드: "검증", "verify", "통과", "끝났어", "완료"
- Stop hook 이 "execute/fix 후 verify 필요" 안내를 출력했을 때
- 사용자가 작업 완료를 묻거나 선언할 때

## 동작
1. 활성 feature 의 verify.md 가 최신인지 확인 (코드 변경보다 newer 인지).
2. stale 이면 `/verify` 실행 → verifier 에이전트가 `scripts/run_verify.sh` 호출.
3. 결과를 verify.md 에 기록 후 사용자에게 보고:
   - **green** → 완료 선언 가능.
   - **red** → [[fix-loop]] 로 연결.

## 금지
- `run_verify.sh` 출력 없이 "통과" 선언.
- "linter 통과했으니 빌드도 되겠지" 같은 추론 (각 단계 모두 실행 + 출력 첨부).
- 한 번 통과한 사실로 이후 변경까지 통과로 간주.
