<!-- 검증 결과 보고서. verifier 에이전트가 매번 새로 작성(덮어쓰기)한다. -->
# Verify — `<feature-slug>`

> 작성자: verifier agent | 실행일: `<YYYY-MM-DD HH:MM>` | 단계: 4/5 (verify)

## 실행 명령
```
scripts/run_verify.sh
```

## 단계별 결과

| # | 단계 | 명령 | 결과 | 소요(s) |
|---|---|---|---|---|
| 1 | typecheck | `<예: pnpm typecheck>` | ✅ PASS / ❌ FAIL | 3.1 |
| 2 | lint | `<예: pnpm lint>` | ✅ / ❌ | 1.2 |
| 3 | test | `<예: pnpm test>` | ✅ / ❌ | 12.4 |
| 4 | build | `<예: pnpm build>` | ✅ / ❌ | 22.0 |

## 종합 판정

**🟢 green** / **🔴 red**

## 실패 상세 (red 일 때만)
> 실패한 단계마다 마지막 30 줄을 그대로 첨부. 요약 금지.

### `<단계 이름>` — exit `<code>`
```
<stdout/stderr 마지막 30 줄>
```

## 다음 단계
- green → 완료
- red → `/fix` 자동 호출 (loop_until_green.sh)
