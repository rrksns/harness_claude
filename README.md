# harness_claude

> Claude Code 하네스 프레임워크 — **plan → prd → execute → verify → fix** 루프를 1급 시민으로 격상한 GitHub Template.

여러 프로젝트에 재사용 가능한 미니멀 하네스. 워크플로우 5단계와 자동 검증 루프, Hook 기반 가드레일로 사용자 개입을 최소화한다.

---

## 무엇을 위한 프레임워크인가

- 새 프로젝트를 시작할 때 **이 저장소를 GitHub Template으로 사용**(`Use this template` 클릭) → Claude Code가 즉시 일관된 워크플로우로 작동.
- 모든 작업은 동일한 5단계 루프를 따르며, 단계별 산출물은 한 폴더(`artifacts/<feature-slug>/`)에 누적되어 추적이 쉬움.
- 검증(verify) 실패 시 fix → 재verify가 자동 반복(최대 3회), 사용자는 escalation 시에만 개입.

## 핵심 워크플로우

```
/plan  →  /prd  →  /execute  →  /verify  →  /fix
                                    ↑          ↓
                                    └──────────┘
                                  (red면 자동 반복)
```

| 단계 | 슬래시 명령 | 산출물 | 다음 단계 트리거 |
|---|---|---|---|
| 계획 | `/plan <feature>` | `artifacts/<slug>/plan.md` | 사용자 승인 |
| 요구사항 | `/prd` | `prd.md` (수용기준 + 테스트 목록) | PostToolUse hook |
| 구현 | `/execute` | `execute.md` (태스크 체크리스트) | Stop hook이 `/verify` 자동 호출 |
| 검증 | `/verify` | `verify.md` (`run_verify.sh` 출력 + 판정) | green=완료, red=`/fix` |
| 수정 | `/fix` | `fix.md` (시도/원인/패치) | 자동 재verify, 3회 실패 시 escalation |

## 폴더 구조

```
harness_claude/
├── .claude/
│   ├── agents/              # 5개 stage 전담 에이전트 (planner/prd-writer/executor/verifier/fixer)
│   ├── commands/            # 5개 슬래시 명령 (/plan /prd /execute /verify /fix)
│   ├── skills/              # 5개 워크플로우 트리거 스킬
│   ├── hooks/               # 6개 가드레일 스크립트
│   └── settings.json        # 권한·훅 등록
├── docs/                    # 프로젝트 영구 문서 (사용자가 채움)
│   ├── ARCHITECTURE.md
│   ├── PROJECT_BRIEF.md
│   └── ADR/                 # 결정 로그
├── templates/               # 단계별 산출물 마크다운 템플릿
├── artifacts/               # feature별 작업 히스토리 (gitignored)
├── scripts/                 # 자동화 (run_verify, loop, scaffold)
├── tests/hook_tests/        # 훅 동작 단위 테스트
├── .github/workflows/       # CI + template-cleanup
├── CLAUDE.md                # 프로젝트 메모리
└── README.md
```

## 구성 요소

### Hooks (자동 가드레일, `.claude/hooks/`)

| Hook | Event | 역할 |
|---|---|---|
| `welcome.sh` | SessionStart | 활성 feature와 5단계 진행 상황 안내 |
| `block-dangerous.sh` | PreToolUse(Bash) | `settings.json` deny 목록 보완, 위험 명령 추가 차단 |
| `docs-sync-check.sh` | PreToolUse(Bash) | `git commit` 직전 문서(README/CLAUDE.md/docs/) 미동기 소프트 리마인더 |
| `prd-gate.sh` | PreToolUse(Write\|Edit) | execute 진입 전 `prd.md` 존재 강제 |
| `verify-suggest.sh` | PostToolUse(Write\|Edit) | 코드 수정 후 `verify.md` 가 stale 이면 `/verify` 안내 |
| `auto-verify.sh` | Stop | execute/fix 종료 시 verify 미실행을 사용자에게 안내 |
| `escalate.sh` | StopFailure | verify-fix 루프 실패 또는 hook 실패 시 escalation |

### Skills (워크플로우 트리거, `.claude/skills/`)

| Skill | 트리거 키워드 | 역할 |
|---|---|---|
| `plan-feature` | "새 기능", "시작하자", "plan" | `/plan` 단계 진입 안내 |
| `write-prd` | "prd", "요구사항", "수용 기준" | 테스트 목록 포함 PRD 작성 |
| `execute-tdd` | "구현", "TDD", "만들어줘" | RED → GREEN → IMPROVE 사이클 진행 |
| `verify-evidence` | "검증", "통과했어?", "끝났어?" | Evidence-Based 완료 선언 강제 |
| `fix-loop` | "실패", "fix", "고쳐줘" | root cause 패치 + 자동 재verify (최대 3회) |

## 시작하기 (이 template을 사용하는 프로젝트 개발자용)

1. GitHub에서 **Use this template** → 새 저장소 생성
2. 로컬 클론 후 `CLAUDE.md`의 placeholder를 본인 프로젝트 정보로 채움
3. `scripts/run_verify.sh`를 프로젝트 build/test/lint 명령으로 수정
4. Claude Code 실행 후 `/plan <첫 기능>`으로 시작

## 핵심 설계 원칙

1. **Evidence before claim** — verify 산출물 없이 "완료" 선언 불가, 훅이 가드.
2. **Artifact per feature, not per phase** — 한 폴더에 5단계 누적.
3. **Loop is first-class** — verify↔fix 자동 반복, 사용자는 escalation만 본다.
4. **Minimal core, skill-extensible** — 5 agents / 5 skills / 6 hooks 출발선 (v1).
5. **Template, not framework dependency** — fork 후 자유 수정, 업스트림 의존 없음.

## 현재 상태

**v1.0 — 핵심 구조 완료**. 자기 검증 자동화 + 다른 프로젝트로의 template 사용 모두 가능.

| 구성 | 수량 | 위치 |
|---|---|---|
| 슬래시 명령 | 5 | `.claude/commands/` |
| 워크플로우 스킬 | 5 | `.claude/skills/<name>/SKILL.md` |
| Stage 에이전트 | 5 | `.claude/agents/` |
| 가드레일 hook | 7 | `.claude/hooks/` |
| 산출물 템플릿 | 5 | `templates/` |
| 자동화 스크립트 | 3 | `scripts/` |
| Hook 단위 테스트 | 27 cases | `tests/hook_tests/run_all.sh` |
| CI workflow | 1 | `.github/workflows/ci.yml` |
| Template-cleanup workflow | 1 | `.github/template-cleanup.yml` |

검증: `bash scripts/run_verify.sh` → 27/27 hook 테스트 PASS + green.

### v2 후보 (미진행)
- parallel-coordinator 에이전트 + dispatching 스킬
- template-cleanup workflow 의 자동 placeholder 치환 (현 v1 은 안내 체크리스트만 출력)
- dogfooding: 본 저장소를 본 워크플로우로 발전시키는 첫 feature

## 라이선스

(TBD — 사용자가 본 저장소를 공개할 때 결정)
