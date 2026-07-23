# Implementation Backlog

Milestones with a hard first-milestone stop-gate. **Nothing past M1 is built until the M1
acceptance criteria are verified and accepted by the human owner.** The point of the first
milestone is to prove the hard part is real before investing in breadth.

---

## M0 — Foundation & evidence  *(in progress)*

Governance + docs + compliance boundary + design canon + toolchain + initial schema/migration +
fixture policy + CI skeleton.

**Acceptance:** the M0 document set exists and is internally consistent (this pass); `TASK-M0-001`
delivers a restorable baseline: repo builds, CI runs the gates on a trivial smoke test, ignore rules
in place, a tagged baseline commit exists.

## M1 — Auditable core (the core thesis)  *(STOP-GATE)*

**Thesis to prove:** an event-sourced core can record and rebuild HOA financial + governance state
**deterministically and tenant-isolated**, and one agent can safely **read** it.

**Scope (aggressively minimal):**
- `event-schema` + `domain-core` + `data-access` (Postgres, migration 0001, RLS) + one projection
  (recommended: `ledger_entries` → basic P&L) + `orchestrator` ingest of one real (anonymized) bank
  or expense fixture.
- One **read-only** Virtual-Manager query path over the read API (e.g. "what's our current
  balance / open tickets") — proving the seam, not the full agent.

**Acceptance criteria (each tied to committed evidence; each check proven able to go red):**
1. `rebuild_determinism` passes — byte-identical rebuild across two runs.
2. `incremental_equals_full` passes — including a split on a state boundary.
3. `idempotent_at_head` passes — re-ingest inserts zero rows, no watermark move.
4. `durable_resume` passes — kill + resume equals uninterrupted run.
5. `tenant_isolation` passes with RLS on **and** off; a deliberately mis-scoped query is blocked;
   seeded cross-tenant bleed is detected (release-blocking).
6. `money_is_integer` + statements reconcile exactly to source events.
7. The read-only VM path returns correct, tenant-scoped data via the typed read API and **cannot**
   write.
8. CI runs all gates + the invariant suite on `main`; secret/PII/audio guard active.

**Out of scope for M1:** any agent that writes; money movement; comms to real parties; voiceprint;
the other three agents; portals beyond a trivial read surface; billing; marketing site.

## M2 — First writing agent, end to end

One agent (recommended: Accountant read/classify with human-in-the-loop, or VM Q&A with citations)
over the read API, emitting evidence-bearing events, with human review for anything money/legal.
Thin portal surface. Cross-family review mandatory (touches money/classification).

## M3 — Breadth

Vendor Locator + Dispatch (approval state machine, owner-only voting, appeal flow, gated payments),
Meeting Manager (transcription, ordered vote tally, consent-gated voiceprint), the portals, tenant
onboarding, billing/subscriptions, support + feedback loop, and the marketing site — each on top of
the proven, tenant-isolated, rebuildable core.

---

*Milestone order is authority rank 6; it yields to the design canon and the constraint docs. Any
change to the M1 stop-gate is a decision-log entry.*
