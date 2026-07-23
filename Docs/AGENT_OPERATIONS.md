# Agent Operations — Roles, Phases, Task Lifecycle

This is the operational how-to for running a unit of work on this project. It instantiates the
operating model (§4–§9) concretely. It is workflow policy (precedence rank 4), never design
authority.

## Roles (summary; full table in operating model §6)

- **Human owner (Ryan)** — merges `main`, issues rulings, approves Tier-D, final acceptance.
- **Local orchestrator** — the lead session: reads the ACTIVE packet, plans, dispatches, assembles
  the completion report.
- **Worker sessions** — scoped executors in isolated branches/worktrees.
- **Same-family reviewer** (fresh Claude) and **cross-family reviewer** (non-Claude) — independent
  review; never author the code they review; never push fixes; never merge.

## The task lifecycle

```
1. DRAFT packet        author writes Tasks/TASK-<ID>.md (goal, authorized, NOT authorized,
                       acceptance criteria w/ evidence, stop conditions, risks); opens a PR.
2. APPROVE             human owner merges the packet PR to main → packet is ACTIVE.
3. BRANCH              orchestrator creates task/TASK-<ID>; checkpoint tag if Tier-C+ looms.
4. BUILD               implement to the spec; write invariant/seeded-defect tests first-class;
                       keep within the "Authorized" list; DRAFT PR while in progress.
5. SELF-VERIFY         run install → lint → typecheck → test (TS) and ruff → mypy → pytest
                       (Python); gather evidence; prove new checks can go red on a seeded defect.
6. COMPLETION REPORT   commit the report (operating model §5) alongside the work; mark PR ready.
7. SAME-FAMILY REVIEW  fresh Claude re-runs gates + reviews adversarially (AGENTS.md).
8. CROSS-FAMILY REVIEW non-Claude reviewer — MANDATORY for money/votes/isolation/schema/compliance.
9. FIX LOOP            writer addresses findings (reviewer does not push fixes); converge in a
                       bounded number of rounds; log residual notes.
10. HUMAN MERGE        human owner merges to main; sets packet COMPLETE; records any ruling in the
                       decision log.
```

## Gates (green before every push; CI enforces on `main`)

- **TypeScript:** `install → lint (eslint) → typecheck (tsc -b) → test (vitest)`.
- **Python:** `ruff → mypy --strict → pytest`.
- **Cross-cutting:** secret scan; "no PII / no real tenant data / no raw audio" guard; the
  invariant suite (`DATA_MODEL.md` §7), including `tenant_isolation` and the seeded-defect proofs.

## Definition of done (a packet is COMPLETE only when)

- All acceptance criteria pass with **committed, independently verifiable evidence.**
- New checks demonstrated to fail on a seeded defect (no false-green).
- Same-family review APPROVE; cross-family review APPROVE where mandatory.
- Completion report committed; decision log/manifest/ADRs updated as needed.
- Human owner has merged.

## Parallelism (only when required — operating model §8.1)

Isolated worktrees on `task/TASK-<ID>-<worker>`; strict disjoint file ownership; single-writer rule
for any shared stateful resource (dev DB, deploy target, live tenant); orchestrator does the
integration on an integration branch. Editor/stateful mutations never run in parallel.

## Stop-and-report triggers

A session stops and reports rather than improvising when: no ACTIVE packet covers the work; a
dependency/precondition is missing; the same operation fails twice; a Tier-D threshold would be
crossed; a compliance boundary would be crossed; an acceptance criterion can't be met as written; or
two authority sources conflict.
