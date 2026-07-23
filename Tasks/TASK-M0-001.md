# TASK-M0-001 — Restorable baseline

**Status:** COMPLETE (pending human merge — see `TASK-M0-001-completion.md`)
**Branch:** task/TASK-M0-001
**Authority sources:** D5, D6, D7, D9, D14; `Docs/PROJECT_OPERATING_MODEL.md` §12; `Docs/IMPLEMENTATION_BACKLOG.md` (M0); `Docs/AGENT_OPERATIONS.md`
**Baseline provenance:** the M0 documentation commit (this doc set), to be tagged `baseline-m0-docs`.
**Milestone context:** M0 Foundation. Gates M1 (nothing in M1 is built until this baseline exists and is accepted). Deliberately the lowest-risk work — no irreversible operations — so later risky work has a known-good fallback.

## Goal

Stand up a **restorable baseline** for the repo: a monorepo skeleton that installs, lints,
typechecks, and runs a trivial smoke test in CI for **both** toolchains (TypeScript and Python),
with ignore rules and the sensitive-data guard in place, and a tagged baseline commit. This proves
the toolchain and the gates work end to end **before** any domain code exists, so every later packet
has something green to fall back to. No schema, no agents, no domain logic yet.

## Authorized

- Create the monorepo scaffold: root workspace config, `packages/`, `apps/`, `services/agents/`
  placeholders (empty packages with a name + a trivial exported function + one test each is fine).
- Add TypeScript toolchain: strict `tsconfig` with project references, ESLint 9 flat config +
  typescript-eslint, Vitest, a trivial passing unit test.
- Add Python toolchain under `services/agents/`: `pyproject.toml`, `ruff`, `mypy --strict`,
  `pytest`, a trivial passing test.
- Add CI (`.github/workflows/`) running, on push/PR to `main`: TS `install → lint → typecheck →
  test`; Python `ruff → mypy → pytest`; a **secret + PII + raw-audio guard** step (may be a simple
  pattern scan for this baseline) that is demonstrated to **fail on a seeded secret** and pass when
  removed.
- Add `.env.example` (no real values), `README` badges/links as needed, and wire lockfiles.
- Tag the baseline commit `baseline-m0-docs` before scaffolding and `baseline-m0-001` after.

## Not authorized

- **No** database, schema, migration, or `events`/projection tables (that is M1 / `DATA_MODEL.md`).
- **No** agent logic, LLM/Whisper/voiceprint integration, or provider credentials.
- **No** real or realistic tenant data, PII, financial records, or audio — not even as fixtures.
- **No** money movement, external network side effects, or comms of any kind.
- **No** changes to any canonical doc's authority or the precedence order.
- **No** merge to `main` (human owner merges); **no** force-push/history rewrite.

## Work items

1. Root monorepo config + workspace layout matching `ARCHITECTURE.md` §2.1 (empty-but-buildable
   packages).
2. TS strict tsconfig + project references + ESLint flat config + Vitest; one trivial test per
   package.
3. Python `pyproject.toml` + ruff + mypy(strict) + pytest under `services/agents/`; one trivial
   test.
4. CI workflow running all gates on `main` PRs, including the sensitive-data guard.
5. Seed a defect to prove the guard goes **red** (a fake secret), capture the red run, then remove
   it and capture green.
6. `.env.example`, ignore-rule verification, lockfiles committed.
7. Tag baseline commits; write the completion report.

## Acceptance criteria (all required; each tied to committed evidence)

1. `npm install` (or chosen PM) + `lint` + `tsc -b` + `vitest` all pass locally and in CI — CI run
   linked.
2. `ruff` + `mypy --strict` + `pytest` all pass locally and in CI — CI run linked.
3. The CI **sensitive-data guard** is demonstrated to **fail on a seeded secret** (linked red run)
   and pass once removed (linked green run) — the false-green proof (D6).
4. `.gitignore` verified: a local `.env` and a dummy `*.wav` are ignored (evidence: `git status`
   showing them untracked).
5. No forbidden content present (no DB/schema/agents/PII) — reviewer confirms against the "Not
   authorized" list.
6. Baseline commit tagged; `git tag` output committed in the completion report; repo restorable to
   the tag.
7. Completion report (operating model §5) committed; PR marked ready; same-family review requested.

## Stop conditions

Stop and report rather than improvise if: a gate cannot be made to pass without adding domain code;
the sensitive-data guard cannot be shown to go red; a toolchain choice would require a new heavy
dependency not obviously justified (record it for a Tier-C decision); or any acceptance criterion
can't be met as written.

## Risks

- **Risk:** scaffolding scope-creeps into real code. → **Mitigation:** the "Not authorized" list;
  reviewer blocks anything beyond empty-but-buildable packages.
- **Risk:** the guard is a false-green (passes because it checks nothing). → **Mitigation:** AC-3
  requires a demonstrated red run on a seeded secret.
- **Risk:** two toolchains diverge in CI. → **Mitigation:** both lanes required green on `main`
  before merge; human owner merges.
