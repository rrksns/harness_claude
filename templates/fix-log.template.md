<!-- 수정 시도 로그. fixer 에이전트가 시도별로 append 한다. -->
# Fix — `<feature-slug>`

> 작성자: fixer agent | 시작일: `<YYYY-MM-DD>` | 단계: 5/5 (fix) | 기반: verify.md (red)

## 형식
한 fix 시도 = 한 섹션. 최대 3 시도. 3 회 모두 실패 시 escalate.sh 가 escalation 섹션 append.

---

## 시도 1
- **시각**: `<YYYY-MM-DD HH:MM>`
- **참조 verify.md**: red 단계 = `<typecheck|lint|test|build>`
- **root cause**: (1-3 줄, 실제 에러 메시지 인용)
- **변경 파일**: `path/to/file:line-range` (여러 개면 나열)
- **패치 요약**: 1-2 줄
- **재verify 결과**: 🟢 green / 🔴 red

---

## 시도 2
(red 인 경우만 추가)

---

## 시도 3
(red 인 경우만 추가)

---

## 결과
- **최종 상태**: ✅ resolved (시도 N 에서 green) / ❌ escalated
- **최종 커밋**: `<hash>` (resolved 일 때만)

<!-- escalation 섹션은 escalate.sh hook 이 자동 append -->
