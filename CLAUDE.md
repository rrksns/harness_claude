# CLAUDE.md

> 이 파일은 Claude Code가 본 저장소에서 작업할 때 자동으로 로드되는 프로젝트 메모리이다.
> **이 template을 사용하는 새 프로젝트는 아래 각 섹션의 `<...>` placeholder를 본인 프로젝트 정보로 교체할 것.**

---

## 1. Project Overview

<프로젝트 이름과 1-2문단 요약. 무엇을 만드는 프로젝트이며 핵심 가치가 무엇인지.>

## 2. Tech Stack & Commands

| 항목 | 값 |
|---|---|
| Language | `<예: TypeScript / Python / Go>` |
| Framework | `<예: Next.js 15 / FastAPI / Gin>` |
| Package Manager | `<예: pnpm / uv / go mod>` |
| Build | `<예: pnpm build>` |
| Test | `<예: pnpm test>` |
| Lint / Typecheck | `<예: pnpm lint && pnpm typecheck>` |
| Dev Server | `<예: pnpm dev>` |

## 3. Workflow

본 프로젝트는 **harness_claude** 5단계 루프를 따른다.

```
/plan  →  /prd  →  /execute  →  /verify  →  /fix  (verify red면 자동 반복)
```

- 모든 작업은 `/plan <feature-slug>`로 시작한다.
- 각 단계 산출물은 `artifacts/<feature-slug>/{plan,prd,execute,verify,fix}.md`에 저장된다.
- 현재 활성 feature는 SessionStart hook이 자동으로 표시한다.
- 검증 실패 → 수정 → 재검증은 자동 루프(최대 3회). 3회 실패 시 사용자에게 escalation 알림.

## 4. Directory Map

| 경로 | 의미 |
|---|---|
| `.claude/` | Claude Code 전용 설정 (agents, commands, skills, hooks, settings) |
| `docs/` | 영구 결정 사항 (ARCHITECTURE, ADR, PROJECT_BRIEF) — 사람이 직접 관리 |
| `templates/` | 워크플로우 산출물 마크다운 템플릿 |
| `artifacts/` | feature별 작업 히스토리 (gitignored) |
| `scripts/` | 자동화 스크립트 (`run_verify.sh`, `loop_until_green.sh`, `new_feature.sh`) |
| `tests/hook_tests/` | 훅 동작 단위 테스트 |

## 5. Verification Contract

`scripts/run_verify.sh`는 본 프로젝트의 단일 검증 진입점이다. 다음을 순서대로 실행하고 모두 통과해야 green이다.

1. `<예: pnpm typecheck>`
2. `<예: pnpm lint>`
3. `<예: pnpm test>`
4. `<예: pnpm build>`

**Evidence-Based 원칙**: 위 스크립트를 실행한 출력 없이 "완료/통과/done" 선언은 금지된다. 훅이 자동 차단한다.

## 6. Conventions

- **커밋 메시지**: `<type>: <description>` (Conventional Commits 권장)
- **브랜치**: `<feature-slug>` 또는 `feat/<feature-slug>` 한 형태로 통일
- **코드 스타일**: `<lint 설정 파일 경로 또는 한 줄 정책>`
- **파일 헤더**: 새 source 파일 첫 줄에 한국어 한 줄 주석으로 역할 명시
- **테스트 우선**: 새 기능은 실패 테스트(RED) → 구현(GREEN) → 정리(IMPROVE) 순서

## 7. Do / Don't

**Do**
- `/plan`으로 시작, 단계 순서 지키기
- 한 feature = 한 `artifacts/<slug>/` 폴더
- verify 출력을 그대로 인용하여 완료 선언

**Don't**
- prd.md 없이 코드 작성 (PreToolUse hook이 차단)
- "should work / probably fine" 같은 추측성 완료 선언
- verify 미수행 상태에서 커밋
- `<프로젝트 고유 금지 사항을 여기에 추가>`

---

> **마지막 업데이트**: Template 골격 — 새 프로젝트는 이 줄을 본인 시각으로 갱신할 것.
> **유지보수자**: `<이름 / 팀>`

---

### 본 저장소(harness_claude self-host)에 적용 시
본 저장소 자체가 프레임워크이자 자기 자신의 dogfooding 대상이다. Template 사용자가 아닌 본 저장소 기여자는 다음을 기억할 것.
- Language: bash + markdown (코드 빌드 없음)
- Test: `tests/hook_tests/` (hook 단위 테스트)
- Verify: `scripts/run_verify.sh` 가 hook 테스트 + (선택) shellcheck 만 실행
- 본 저장소 작업도 `/plan → /prd → /execute → /verify → /fix` 워크플로우 적용 (dogfooding)
