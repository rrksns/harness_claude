<!-- TDD 구현 로그. executor 에이전트가 append-only 로 누적한다. -->
# Execute — `<feature-slug>`

> 작성자: executor agent | 시작일: `<YYYY-MM-DD>` | 단계: 3/5 (execute) | 기반: prd.md

## 형식
한 TDD 사이클 = 한 섹션. 시간순으로 append.

---

## 사이클 1 — `<테스트 항목 이름>`

- **시작**: `<YYYY-MM-DD HH:MM>`
- **대상 수용 기준**: FR-1
- **RED**: 작성한 실패 테스트 — `path/to/test:line`
- **GREEN**: 최소 구현 — `path/to/impl:line`
- **IMPROVE**: 리팩터링 노트 (없으면 "none")
- **COMMIT**: `<hash>` — `<commit message>`
- **블로커/결정**: (있을 때만 1-2 줄)

---

## 사이클 2 — ...

(반복)

---

## 종료
- **최종 사이클 수**: N
- **소진된 테스트 항목**: M / 전체 K
- **남은 항목**: (있다면 나열)
- **다음 단계**: `/verify`
