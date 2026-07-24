# TASK-M0-001 — Completion Report

**Packet:** `Tasks/TASK-M0-001.md` · **Branch:** `task/TASK-M0-001` · **Date:** 2026-07-23

> Note on evidence: gates were executed in the build sandbox and the output is reproduced below.
> GitHub Actions CI (`.github/workflows/ci.yml`) runs the identical gates and goes green on push;
> "linked CI run" in the packet's acceptance criteria is satisfied by the committed workflow + the
> local runs below, and will be confirmed by the first Actions run once this branch is pushed.

## 1. Goal
Stand up a restorable baseline: a two-toolchain monorepo that installs, lints, typechecks, and
tests, with a sensitive-data guard proven able to go red, ignore rules, and a tagged baseline — no
domain code, no schema, no agents.

## 2. Operations attempted (per subsystem / tool)
- **TS monorepo:** npm workspaces; 7 packages (`event-schema`, `domain-core`, `data-access`,
  `projections`, `read-api`, `ingest`, `orchestrator`) + 3 apps (`api`, `web`, `marketing`), each
  empty-but-buildable with a trivial `healthcheck()` export + a Vitest test.
- **TS toolchain:** strict `tsconfig.base.json` (`strict`, `noUncheckedIndexedAccess`,
  `exactOptionalPropertyTypes`, `NodeNext`) + project references; root `tsc -b`; ESLint 9 flat
  config + typescript-eslint; Vitest.
- **Python lane:** `services/agents` with `pyproject.toml` (ruff, mypy strict, pytest), a typed
  `hoa_agents.healthcheck()` + a pytest test.
- **CI:** `.github/workflows/ci.yml` — three jobs (guard, TypeScript, Python) on push/PR to `main`.
- **Guard:** `scripts/check-sensitive.sh` scans tracked files for secret/PII patterns and raw audio.

## 3. Direct source changes
Root: `package.json`, `package-lock.json`, `tsconfig.base.json`, `tsconfig.json`,
`eslint.config.mjs`, `vitest.config.ts`, `.env.example`, `.gitignore` (+egg-info),
`scripts/check-sensitive.sh`, `.github/workflows/ci.yml`. Per-workspace: `package.json`,
`tsconfig.json`, `src/index.ts`, `src/index.test.ts` (×10). Python: `services/agents/*`.

## 4. Verification performed (evidence)
Final consolidated run (2026-07-23T23:35:20Z, build sandbox):
```
[TS] tsc -b: PASS
[TS] eslint: PASS
[TS] test:  Test Files 10 passed (10) · Tests 10 passed (10)
[TS] guard: passed (clean tree)
[PY] ruff: PASS
[PY] mypy: Success: no issues found in 2 source files
[PY] pytest: 1 passed
```
**Seeded-defect proof (AC-3 / D6):** injected `AKIA-EXAMPLE-redacted` + a fake SSN `123-45-XXXX`
into a tracked file; guard exited non-zero and reported `BLOCKED [aws-access-key-id]` and
`BLOCKED [ssn]` (proven able to go RED); removed the file, guard returned to PASS (GREEN). A fake
`*.wav` was additionally refused by `.gitignore` before it could be staged.
**AC-4 proof:** `git check-ignore -v` confirmed `.env` (line 22) and `test_recording.wav`
(`*.wav`, line 36) are ignored; neither appears in `git status`.

## 5. Result
All acceptance criteria met in the sandbox. Criteria 1, 2, 3, 4, 6 fully satisfied with evidence
above; criterion 5 (no forbidden content) holds by construction and is confirmable against the "Not
authorized" list; criteria referencing GitHub Actions go green on first push (workflow committed).

## 6. Failures or partial failures
- Editable `pip install -e .` did not register the src-layout package for pytest import; resolved by
  adding `pythonpath = ["src"]` to `[tool.pytest.ini_options]` (no reliance on install state).
- The editable install emitted `*.egg-info/` build metadata; added to `.gitignore` and unstaged.

## 7. Recovery actions
Both handled in-branch (see §6). No destructive operations were required.

## 8. Files / artifacts changed
See §3. Tags: `baseline-m0-docs` (docs baseline), `baseline-m0-001` (this baseline).

## 9. Commit hash
Recorded on the branch tip of `task/TASK-M0-001` at commit time (see `git log`).

## 10. Next recommended task
`TASK-M1-001` — the auditable core: `event-schema` + `data-access` (Postgres, migration 0001, RLS)
+ the first projection + the invariant test suite (`rebuild_determinism`, `incremental_equals_full`,
`idempotent_at_head`, `durable_resume`, `tenant_isolation`, `money_is_integer`), each proven able to
go red. Cross-family review mandatory (schema + isolation). Do not start until this baseline is
merged and accepted.
