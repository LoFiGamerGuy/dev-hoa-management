# TASK-M1-001 — Auditable core: event store, first projection, invariant suite

**Status:** DRAFT
**Branch:** task/TASK-M1-001
**Authority sources:** D2, D3, D6, D11, D14; `Docs/ARCHITECTURE.md` §3–§6; `Docs/DATA_MODEL.md` (all); `Docs/IMPLEMENTATION_BACKLOG.md` (M1); `Docs/PROJECT_OPERATING_MODEL.md` §3–§4
**Baseline provenance:** starts from `baseline-m0-001` (the merged M0 restorable baseline).
**Milestone context:** M1 — the core-thesis stop-gate. **Nothing past M1 is built until M1 is verified and accepted** (`IMPLEMENTATION_BACKLOG.md`). This packet delivers the auditable, tenant-isolated, rebuildable event core; the read-only Virtual-Manager read-seam proof is carved into the follow-up **TASK-M1-002** (see Note on scope).

## Goal

Prove the core thesis: *an event-sourced core can record and rebuild HOA financial state
**deterministically and tenant-isolated**.* Build the append-only `events` store in Postgres
(migration 0001 + row-level security), the transactional-watermark writer, `domain-core` reducers,
one projection (`ledger_entries` → a basic P&L rollup), and orchestrated ingestion of **one
anonymized expense/bank fixture** — all covered by the first-class invariant test suite from
`DATA_MODEL.md` §7, each test proven able to go **red** on a seeded defect. Headless: no agents, no
UI, no money movement.

## Authorized

- Implement `packages/event-schema`: the typed event envelope + payload types for
  `expense.recorded`, `expense.categorized`, `deposit.recorded`, `bank.balance.observed`
  (validation of `payload` against these types before insert).
- Implement `packages/data-access`: Postgres connection layer; `migrations/0001_init.sql`
  (`schema_migrations`, `events` with unique indexes + RLS policy, `projection_state`) exactly per
  `DATA_MODEL.md` §2/§4/§6; a forward-only migration runner that refuses a newer-than-code schema;
  the **transactional-watermark writer** (writes + watermark in one transaction); tenant scoping +
  `app.tenant_id` session variable for RLS.
- Implement `packages/domain-core`: pure reducers/projectors (no I/O), deterministic, no
  `Date.now()`/`Math.random()`/ambient `new Date()`; money as integer cents; ordering by
  `(stream, seq)`.
- Implement `packages/projections`: `ledger_entries` projector (+ its `projection_state` row and a
  `version`), producing a basic P&L rollup that reconciles exactly to source events.
- Implement `packages/ingest` + minimal `packages/orchestrator`: normalize + recognize **one** real
  (anonymized) expense/bank fixture into events with a stable `natural_key`; resumable-by-watermark.
- Add **anonymized fixtures** + golden test(s) for the one recognizer (per `CONTRIBUTING.md`).
- Write the invariant suite (see Acceptance) and a local Postgres test harness; add a Postgres
  **service** to the `python`/`typescript` CI (or a dedicated `data` job) so the suite runs in CI.
- Update `DATA_MODEL.md` only if the implemented schema legitimately refines it (same PR), and add
  an ADR if a non-trivial choice arises (e.g. migration-runner or test-harness approach).

## Not authorized

- **No** agents / LLM / Whisper / voiceprint; **no** `read-api` consumer beyond what a test needs
  (the read-only VM path is **TASK-M1-002**).
- **No** UI / portal / marketing app work.
- **No** money movement, external comms, or any Tier-D action.
- **No** real tenant data, PII, or raw audio — fixtures are synthetic/anonymized only.
- **No** projection tables or event types beyond those listed above (Vendor/Meeting/Vote streams are
  later milestones).
- **No** LLM/agent call anywhere in derivation code (would break determinism — D11).
- **No** edit to the precedence order or any decision-log line; **no** merge to `main`; **no**
  force-push.

## Work items

1. `event-schema`: envelope + the four payload types + a runtime validator; unit tests.
2. `data-access`: `0001_init.sql`; migration runner (forward-only, refuses newer schema, one
   transaction per migration); connection + tenant-scoping + RLS session variable.
3. `data-access`: the transactional-watermark writer (writes + `projection_state.watermark` in one
   transaction; idempotent via `events_natural_key_uq`).
4. `domain-core`: pure reducers for the four event types; the `ledger_entries` projector logic
   (integer cents; `(stream, seq)` ordering).
5. `projections`: persist `ledger_entries` + basic P&L rollup; version-bump rebuild support.
6. `ingest`/`orchestrator`: one anonymized fixture → events (stable `natural_key`); resumable.
7. Invariant suite (§ Acceptance) + Postgres CI harness; prove each check can go red.
8. Docs sync (`DATA_MODEL.md` if refined; ADR if needed); completion report.

## Acceptance criteria (all required; each tied to committed evidence; each check proven able to go red)

1. **`rebuild_determinism`** — full rebuild from the log is byte-identical across two independent
   runs.
2. **`incremental_equals_full`** — many random batch splittings equal one full rebuild, including a
   split landing on a state boundary (e.g. mid-reconciliation).
3. **`idempotent_at_head`** — re-running ingest/projection at head inserts zero rows and moves no
   watermark.
4. **`durable_resume`** — killing the pipeline mid-stream and resuming yields a result identical to
   an uninterrupted run.
5. **`tenant_isolation`** — with two tenants seeded on colliding `stream_id`s: no read/projection/
   rebuild returns another tenant's row, with RLS **on and off**; a deliberately mis-scoped query is
   blocked by RLS; seeded cross-tenant bleed is **detected** (this test failing open is a release
   blocker).
6. **`money_is_integer`** — property test: no money field is ever a float; the P&L reconciles exactly
   to the cent against source events.
7. **`version_bump_rebuild`** — bumping the `ledger_entries` projector version wipes exactly its
   outputs (+ dependents) and rebuilds them, leaving others untouched.
8. **Recognizer golden test** — the one anonymized fixture parses to the exact expected events
   (provenance: rule id, dialect, raw input + position present).
9. **Gates green in CI** — TS `lint · typecheck · test`, Python `ruff · mypy · pytest`, the guard,
   **and** the invariant suite against a Postgres service — CI run linked.
10. **Seeded-defect proofs** — for each of criteria 1–8, a committed demonstration (or documented
    procedure with captured output) that the check goes **red** when the invariant is deliberately
    broken (e.g. inject a `Date.now()` into a reducer; drop the RLS policy; store a money value as a
    float). No false-green.
11. **Completion report** committed; PR marked ready; **same-family review** requested; **cross-family
    review requested/obtained** (MANDATORY — this PR touches the event schema, a migration, and
    tenant isolation).

## Stop conditions

Stop and report rather than improvise if: any invariant test cannot be shown to go red; Postgres/RLS
cannot be provisioned in CI without new heavy infrastructure (record for a Tier-C decision); the one
fixture cannot be anonymized while preserving the structure the recognizer needs; the schema as built
would diverge from `DATA_MODEL.md` in a way that isn't a clean refinement; or any acceptance
criterion can't be met as written.

## Risks

- **Risk (highest): `tenant_isolation` false-green** — a test that passes while leaking a tenant's
  row. → **Mitigation:** AC-5 + AC-10 require a seeded cross-tenant bleed that the test detects;
  cross-family review required; treated as release-blocking.
- **Risk:** nondeterminism creeps into derivation (ambient time/RNG). → **Mitigation:** lint rule
  banning `Date.now()`/`Math.random()`/`new Date()` in `domain-core`/`projections`; AC-1/AC-2 +
  seeded-defect proof.
- **Risk:** float money. → **Mitigation:** integer-cents types in `event-schema`; AC-6 property test.
- **Risk:** migration runner applies out of order / allows a newer schema. → **Mitigation:** runner
  refuses newer-than-code; one transaction per migration; test both.
- **Risk:** packet too large to review well. → **Mitigation:** read-seam carved to M1-002; if the
  core itself proves too big, split `data-access`/migration from `projections` into M1-001a/b (record
  the split as a decision-log entry rather than silently expanding).

## Note on scope (M1 split)

Per `IMPLEMENTATION_BACKLOG.md`, M1 also includes a **read-only Virtual-Manager query path** proving
the read seam. To keep each packet reviewable, that is carved into **TASK-M1-002** (thin `read-api` +
one read-only query, no writes), which depends on this packet. This split is recorded as **D18** so
the backlog and packets don't silently diverge.
