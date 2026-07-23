# Data Model — HOA Management Platform

**Status:** Canonical · **Change control:** every schema change is a numbered migration + ADR if
structural

The system of record is an **append-only event log in Postgres**, partitioned by tenant. Every
read model is a **projection** — a pure, deterministic, fully rebuildable function of the events.
This document defines the event envelope, the core tables, migration 0001, and the invariants the
test suite must assert. SQL below is illustrative (Postgres dialect); the authoritative schema is
whatever migration files land in `packages/data-access/migrations/`, and each must match this doc
or update it in the same PR.

---

## 1. Core principles (restated so this doc stands alone)

- Append-only events are truth; everything else is a rebuildable projection.
- Order by `(stream_id, seq)`, never timestamp alone.
- Advance the watermark in the **same transaction** as the writes it accounts for.
- No floats in money data — integer **minor units (cents)**; rates as integer fixed-point.
- Anything inferred carries `evidence_type` + `confidence ∈ [0,1]`; `unknown` is first-class;
  human corrections override and persist.
- Every row carries `tenant_id`; RLS enforces isolation as a backstop.
- Forward-only migrations; refuse a DB whose schema version exceeds the code.

---

## 2. The event envelope

Every event, regardless of domain type, shares one envelope:

```sql
CREATE TABLE events (
    tenant_id      uuid        NOT NULL,
    stream_id      text        NOT NULL,          -- tenant-scoped aggregate id, e.g. 'ledger', 'ticket:<id>', 'meeting:<id>'
    seq            bigint      NOT NULL,          -- monotonic per (tenant_id, stream_id); the tiebreak ordering key
    event_id       uuid        NOT NULL,          -- globally unique; idempotency handle
    event_type     text        NOT NULL,          -- e.g. 'expense.recorded', 'vote.cast'
    event_version  int         NOT NULL,          -- schema version of THIS event type's payload
    occurred_at    timestamptz NOT NULL,          -- domain time (UTC), informational; NOT an ordering key
    recorded_at    timestamptz NOT NULL,          -- ingestion time (UTC), informational
    payload        jsonb       NOT NULL,          -- the typed event body (validated against event-schema)
    provenance     jsonb       NOT NULL,          -- source of this event (see §3)
    natural_key    text        NULL,              -- for idempotent ingestion of external inputs (see §5)
    PRIMARY KEY (tenant_id, stream_id, seq)
);

CREATE UNIQUE INDEX events_event_id_uq       ON events (event_id);
CREATE UNIQUE INDEX events_natural_key_uq    ON events (tenant_id, event_type, natural_key)
    WHERE natural_key IS NOT NULL;              -- replay of already-seen input inserts zero rows

-- Row-level security backstop (in addition to app-layer tenant scoping)
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
CREATE POLICY events_tenant_isolation ON events
    USING (tenant_id = current_setting('app.tenant_id')::uuid);
```

- `payload` is validated against the `event-schema` package before insert. An event whose payload
  fails validation is never written.
- `event_version` lets a payload shape evolve; older versions remain readable (upcasting happens in
  `domain-core`, deterministically, at read time — never by rewriting stored events).
- Events are **immutable**. A mistake is corrected by a *new* compensating event, never an update.

---

## 3. Provenance (who/what produced the event)

```jsonc
// provenance shape
{
  "source": "ingest" | "human" | "agent" | "system",
  "actor": "user:<id>" | "agent:accountant" | "orchestrator" | "bank-import:v2",
  "model": "…",                 // when source=agent: model + version
  "prompt_version": "…",        // when source=agent
  "input_ref": "…",             // raw input handle + position (for ingest/recognizers)
  "rule_id": "…", "dialect": "…" // for format recognizers
}
```

For anything **inferred** (a category, a speaker-ID, a legal reading), the payload additionally
carries:

```jsonc
{
  "evidence_type": "exact-match" | "heuristic" | "model" | "human" | "unknown",
  "confidence": 0.0,            // the single deliberate float
  "cited_source": "CCIOA §38-33.3-…" | "bylaws §4.2" | null,   // required for legal/fee logic
  "superseded_by": "<event_id>" | null                         // human correction chains
}
```

**Resolution rule:** when two events attribute the same thing, the higher `confidence` wins; a
`source:"human"` correction outranks any model/heuristic regardless of confidence and persists as
the truth. All of this is reconstructable from the log — the projection just applies the rule.

---

## 4. Projections (rebuildable read models)

Projections are derived tables, each owned by one projector with a `version`. Examples mapped to
the four agents in `DOMAIN_SPEC.md`:

| Projection | Built from events | Serves |
|---|---|---|
| `ledger_entries` | `expense.recorded`, `expense.categorized`, `payment.transmitted`, `deposit.recorded` | Accountant: P&L, balance sheet, income statement, budget vs actual |
| `account_balances` | balance-affecting events + imported `bank.balance.observed` | Accountant: balances, threshold alerts, CD maturities |
| `service_tickets` | `ticket.opened`, `ticket.updated`, `ticket.assigned`, `ticket.closed` | Virtual Manager: open tickets (item, date, status, vendor) |
| `vendors` | `vendor.listed`, `vendor.rated`, `vendor.complaint.filed` | Vendor Dispatch: directory, owner-only ratings, complaints |
| `approvals` | `invoice.submitted`, `approval.requested`, `approval.decided`, `appeal.filed` | Vendor Dispatch: who-pays-what, appeal state |
| `meeting_minutes` | `meeting.started`, `utterance.transcribed`, `motion.raised`, `vote.cast`, `motion.resolved` | Meeting Manager: minutes, motion/vote tallies, summaries |
| `governing_docs_index` | `document.ingested`, `document.section.extracted` | All agents: retrieval + citation |

Each projector table includes bookkeeping:

```sql
CREATE TABLE projection_state (
    projector    text        NOT NULL,
    tenant_id    uuid        NOT NULL,
    version      int         NOT NULL,       -- bump to force a rebuild of this projector + dependents
    watermark    bigint      NOT NULL,       -- last (global) event position applied
    PRIMARY KEY (projector, tenant_id)
);
```

The **watermark advances in the same transaction** as the projected rows it accounts for.

---

## 5. Ingestion & the transactional-watermark invariant

External inputs (bank exports, invoices, uploaded docs) are normalized, recognized, and turned into
events by `ingest` + `orchestrator`. Idempotency:

- Each recognized record computes a stable `natural_key` (e.g. `bank-txn:<acct>:<date>:<amount>:<hash>`).
- Insert uses the `events_natural_key_uq` index; a replay of already-seen input inserts **zero**
  rows and moves **no** watermark.
- The ingest watermark (position in the source) and the event writes commit **together** or roll
  back **together**. There is no path that commits one without the other.

---

## 6. Migration 0001 (the starting schema)

`packages/data-access/migrations/0001_init.sql` creates: `schema_migrations`, `events` (with the
unique indexes + RLS policy), and `projection_state`. No projection tables yet — those arrive with
their projectors so each is a numbered migration alongside real fixtures and tests.

```sql
-- 0001_init.sql (illustrative)
CREATE TABLE schema_migrations (
    version     int         PRIMARY KEY,
    applied_at  timestamptz NOT NULL DEFAULT now(),
    name        text        NOT NULL
);

-- events + indexes + RLS policy (see §2)
-- projection_state (see §4)

INSERT INTO schema_migrations (version, name) VALUES (1, '0001_init');
```

Rules enforced by the migration runner: apply forward-only, in order; each migration + its
`schema_migrations` row in one transaction; **refuse to start if the DB's max applied version is
greater than the code's known max** (a newer DB than the code understands).

---

## 7. Invariant test suite (first-class; write these before/with the code)

Named tests that assert the architecture §6 invariants. Each must be shown to **fail on a seeded
defect** before it is trusted (false-green rule):

1. `rebuild_determinism` — full rebuild from the log is byte-identical across two independent runs.
2. `incremental_equals_full` — many random batch splittings equal one full rebuild, including a
   split landing on a state boundary (mid-reconciliation; mid-meeting between a motion and its vote).
3. `idempotent_at_head` — re-run ingest/projection at head inserts zero rows, moves no watermark.
4. `version_bump_rebuild` — bumping a projector version rebuilds exactly it + dependents.
5. `durable_resume` — kill mid-stream, resume; identical to an uninterrupted run.
6. `tenant_isolation` — no read/projection/rebuild returns another tenant's row; seed two tenants
   with colliding stream ids and assert zero cross-tenant bleed with RLS on **and** off; assert RLS
   blocks a deliberately mis-scoped query. (A pass that returns the other tenant's row is a release
   blocker.)
7. `money_is_integer` — a property test that no money field is ever a float; classification totals
   reconcile exactly to the cent.
8. `vote_ordering` — motions/votes ordered by `(stream, seq)` produce a stable, correct tally under
   same-timestamp events.

---

## 8. Isolation invariants (call-out)

Tenant isolation is enforced in **two independent layers** so a bug in one cannot leak data:

1. **App layer** — every data-access call is tenant-scoped; a query without a `tenant_id` scope is
   a lint/review failure.
2. **Database layer** — RLS policies keyed on `app.tenant_id` (a per-request session variable set
   by the data-access layer) block any row outside the current tenant.

The `tenant_isolation` test exercises both, and the false-green corollary applies with full force.

---

*If the code and this document disagree, they are reconciled in one PR — never left to drift.*
