# Architecture — HOA Management Platform

**Status:** Canonical · **Change control:** PR + ADR for structural changes

This document is the architecture canon. It re-instantiates the predecessor **local-first**
engineering charter for this project's actual shape — a **multi-tenant, tenant-isolated cloud
SaaS** — while keeping every invariant that made the reference design trustworthy: an append-only
event log as the single source of truth, rebuildable projections, deterministic replay, evidence +
confidence on anything inferred, and external-format discipline. Where the original said
"local-first, no cloud, no network," we say **"cloud-first, tenant-isolated, least-privilege."**
The *invariants are preserved; the deployment posture is inverted.* (See `ADR-0001`.)

---

## 1. What changed from the reference charter, and why

| Reference charter (local-first) | This project (cloud SaaS) | Rationale |
|---|---|---|
| SQLite in the OS app-data dir | **Postgres** as system of record, one logical database with a `tenant_id` on every row + row-level security | Multi-tenant; concurrent writers; managed backups |
| No cloud account, no network, no telemetry | Cloud-hosted; **network calls are explicit, least-privilege, and logged**; product telemetry is opt-in and PII-free | It's a SaaS; but the *discipline* of "no silent network/side effects" survives |
| Single desktop UI | **Web app** (thin) + resident/board/manager portals + a marketing site | The product is multi-party and remote |
| Core packages carry zero runtime deps | Core **domain** packages stay dependency-light and pure; heavy deps (DB driver, AI SDKs, audio) are confined to the one layer that needs them | Same principle, applied per-layer |
| — | **Python AI/agent layer** alongside the TS core | The product is agent-heavy (LLMs, Whisper, voiceprint); best tool per job (see `ADR-0002`) |

**Unchanged and non-negotiable:** append-only events as truth; projections fully rebuildable from
events; deterministic replay; the transactional-watermark invariant; order by `(stream, seq)` not
timestamp; no floats in domain money data; evidence + confidence + "unknown" for anything inferred;
a fixture + test per recognizer; retain-the-unknown; every schema change a numbered migration.

---

## 2. Stack & project shape

- **Monorepo, workspace-per-layer.** One package per architectural layer under `packages/`; apps
  (web, API, marketing) under `apps/`; the Python agent layer under `services/agents/`.
- **TypeScript, strict.** `strict: true`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`,
  `NodeNext` resolution so core packages run directly under Node in CI/tests without a bundler.
  Project references + `tsc -b`.
- **Python, typed.** The agent layer is Python (3.12+), `mypy --strict`, `ruff`, `pytest`. It is a
  **client of the core's typed read/write API** — it never touches the database directly.
- **Postgres** via a single well-guarded data-access layer. Row-level security enforces `tenant_id`
  isolation as a backstop *in addition to* app-level scoping (defense in depth).
- **Testing:** Vitest (TS), pytest (Python). **Lint:** ESLint 9 flat config + typescript-eslint;
  ruff. Dependencies pinned; lockfiles committed. No new external dep without a reason recorded in
  the packet (Tier-C, cross-family review).

### 2.1 Proposed package layout

```
packages/
  event-schema/     # typed event definitions; zero deps; the shared contract
  domain-core/      # pure domain logic: reducers/projectors, invariants; no I/O
  data-access/      # Postgres access, migrations, RLS, the transactional-watermark writer
  projections/      # derived read models (ledgers, balances, tickets, minutes) built from events
  read-api/         # the typed read seam the UI + agents consume (no engine internals leak)
  ingest/           # normalize + recognize external inputs (bank files, invoices, docs) -> events
  orchestrator/     # headless: source -> parse -> enrich -> store, with durable resume
apps/
  api/              # HTTP/RPC surface over read-api + command handlers
  web/              # thin resident/board/manager portals
  marketing/        # the public site (request demo, lead capture)
services/
  agents/           # Python: Virtual Manager, Accountant, Vendor Dispatch, Meeting Manager
    common/         # shared agent scaffolding: retrieval, guardrails, citation, audit emit
    virtual-manager/
    accountant/
    vendor-dispatch/
    meeting-manager/
```

---

## 3. The layered pipeline (the backbone)

One-directional pipeline of small, independently testable stages:

```
  source/ingest  →  normalize  →  recognize/parse  →  typed append-only EVENTS  (Postgres)
        →  resolve/enrich  →  PROJECTIONS (derived read models)  →  typed read API  →  UI + Agents
```

Rules that make this hold:

- **The domain core is separate from the UI *and* the agents.** Both the web app and the Python
  agents consume the **typed read API** (the seam). No UI or agent code reaches into
  parser/DB/projection internals. This lets the UI and agents change without touching the engine,
  and lets the engine be exercised headless.
- **A headless orchestrator wires the stages** (source → parse → enrich → store) with durable
  resume. Build this seam **before** the UI or agents, or they silently become the integration
  layer — an anti-pattern.
- **Agents are consumers, not a backdoor.** An agent that needs to *change* state does so by
  **emitting a command that becomes an event through the same validated path** — never by writing a
  projection or a raw row. Agent-originated events carry provenance (which agent, which model,
  which prompt/version) and, where they assert a fact, evidence + confidence.
- **Resumable by position.** Track progress as a `(cursor, seq)` watermark so processing stops and
  resumes with no loss and no duplication.
- **Deterministic.** Same input ⇒ same output, across runs and machines. LLM/agent calls are *not*
  deterministic and therefore **never sit inside projection/derivation code**; their outputs enter
  the system only as evidence-bearing events, so replay stays deterministic even though the agents
  are not.

---

## 4. Multi-tenancy & isolation (the new backbone rule)

- **Every domain row carries `tenant_id`** (the association / management-company account). Every
  query is tenant-scoped at the app layer; **Postgres row-level security** enforces the same
  boundary as a backstop so an app-layer bug cannot leak across tenants.
- **The event stream is partitioned by tenant.** `stream_id` is always tenant-scoped; there is no
  cross-tenant stream. Rebuilds, exports, and projections are per-tenant.
- **Isolation is a tested invariant, not a hope.** See `DATA_MODEL.md` §"Isolation invariants" and
  the operating model's false-green rule: a test that passes while returning another tenant's row is
  a catastrophic false-green and a release blocker.
- **Per-tenant branding/config** (logo, name, management company, human contact — the header fields
  from the Virtual Manager sketch) is tenant configuration data, never hard-coded, and never mixed
  into another tenant's rendering.

---

## 5. Data model discipline (summary; full detail in `DATA_MODEL.md`)

- **Append-only events are the single source of truth.** Every rollup, balance, ticket state,
  minute, and vote tally is a **projection** — a pure, deterministic function of the events, fully
  rebuildable. Never store derived state that can't be regenerated.
- **Forward-only numbered migrations.** A `schema_migrations` table records applied versions; each
  migration + its bookkeeping row commit in one transaction; refuse to open a DB whose schema is
  newer than the code. No down-migrations; "undo" is restore-from-backup.
- **The transactional-watermark invariant.** Advance the progress watermark in the **same
  transaction** as the writes it accounts for. No path commits data without advancing the watermark
  or vice-versa. Idempotent re-ingestion via a `UNIQUE` key on natural position.
- **Order by `(stream_id, seq)`, never timestamp alone.** A monotonic per-stream `seq` is the
  tiebreak; time-only ordering is a latent bug (critical for vote sequencing and ledger ordering).
- **No floats in domain money data.** Money as integer minor units (cents); percentages as integer
  fixed-point (e.g. milli-percent for interest/assessment rates). The single deliberate float is a
  `confidence` in `[0,1]`.
- **Evidence & confidence for anything inferred.** No agent or heuristic attributes, classifies
  (e.g. an expense category), links a vendor, identifies a speaker, or interprets a governing-doc
  clause *silently.* Each derived attribution carries `evidence_type` + `confidence`; conflicts
  resolve by confidence with an audit trail; **human corrections are first-class**, override
  heuristics/agents, and persist. **"unknown" is a first-class value** — prefer explicit
  uncertainty to a guess, especially for money and legal conclusions.

---

## 6. Determinism & rebuildability (invariants you must test)

Write tests that assert these directly (see `DATA_MODEL.md` for the exact suite):

1. **Rebuild determinism** — rebuilding all projections from the event log yields byte-identical
   rows across runs and machines. Enforce with UTC handling, fixed `(stream, seq)` ordering, and
   **no `Date.now()` / `Math.random()` / ambient `new Date()`** in derivation code (seed any RNG).
2. **Incremental == full rebuild** — applying events in arbitrary batch splittings equals one full
   rebuild. Test with many split points, including one landing exactly on a state boundary (e.g.
   mid-meeting, mid-reconciliation).
3. **Idempotency** — re-running ingestion / projection at head is a no-op (watermark + `UNIQUE`).
4. **Version-bumped rebuild** — bumping a projector's version wipes exactly that projector's outputs
   *and its dependents*, rebuilds them, leaves others untouched.
5. **Durable resume** — kill the pipeline mid-stream and resume; the result is identical to an
   uninterrupted run; enrichment/attribution state that isn't persisted is rebuilt from events
   before resuming.
6. **Tenant isolation (new)** — no rebuild, projection, or read ever returns a row for a tenant
   other than the one scoped; RLS-off and RLS-on paths agree on in-tenant results and RLS blocks
   cross-tenant reads.

---

## 7. External-format & AI-output discipline

The reference charter's "external-format discipline" applies to everything the platform consumes
that it doesn't control — bank/statement exports, vendor invoices/estimates, uploaded governing
docs — **and is extended to cover AI/agent outputs**, which are treated as another untrusted,
provenance-bearing external source.

- **Never fabricate a format.** Implement a recognizer only for a record shape you have a *real
  (anonymized) sample* of. No sample ⇒ document as UNVERIFIED, implement nothing.
- **Fixture + golden test per recognizer.** Every rule has ≥1 anonymized fixture and a golden test
  asserting the full parsed output. Recognizers carry provenance: rule id, format/dialect id, raw
  input + position on every emitted event.
- **Retain the unknown.** Unmatched input becomes first-class `raw_unknown` events; measure the
  unmatched rate; ship triage tooling that reports normalized, anonymized shapes of unknowns. A
  rising unmatched rate is your format-drift signal.
- **Version the format.** Tag every rule with a format/dialect id; support a registry where a new
  version *extends* the last. Adding a format version is a **data update (fixtures + rules), not a
  rewrite.**
- **AI outputs are evidence, never authority.** An agent's classification, transcription,
  speaker-ID, or legal reading enters as an event carrying `{agent, model, prompt_version,
  evidence_type, confidence, cited_source}`. Below a confidence threshold, or on any money/legal
  conclusion, it routes to human review rather than committing silently. Agents **cite the specific
  governing-doc/statute section** for any legal or fee logic (mirrors the "Are you sure you'd like
  to appeal?" flow in the Vendor Dispatch sketch).

---

## 8. Security & privacy posture (summary; full detail in `SECURITY_AND_PRIVACY.md`)

- Tenant isolation (app + RLS), encryption in transit and at rest, least-privilege service
  credentials, no secrets/PII/real audio in the repo.
- **Voiceprint is biometric data** — captured only with recorded consent, stored encrypted,
  isolated per tenant, deletable on request; treated as Tier-D to enable.
- **Money movement is human-gated** — the platform records, classifies, routes, and *initiates on
  approval*; it is not a money transmitter of record and moves nothing without an authorized
  approval in the loop (see `COMPLIANCE_BOUNDARIES.md`).

---

## 9. Milestone shape (see `IMPLEMENTATION_BACKLOG.md` for criteria)

- **M0 — Foundation & evidence.** Governance, docs, compliance boundary, this architecture + data
  model + domain spec, toolchain, initial schema/migration, fixture policy, CI skeleton.
- **M1 — Auditable core.** Postgres event store + one projection, deterministic replay, resumable
  ingestion, transactional-watermark invariant, tenant-isolation invariant, the full §6 test suite.
  Headless; no agents yet beyond one **read-only** Virtual-Manager query path proving the read seam.
- **M2 — First agent, end to end.** One agent (recommended: Accountant read/classify, or Virtual
  Manager Q&A) over the read API, emitting evidence-bearing events, with human-in-the-loop review
  for anything money/legal. Thin portal surface.
- **M3 — Breadth.** The remaining agents (Vendor Dispatch, Meeting Manager), portals, billing,
  onboarding, marketing site — each on top of the rebuildable, tenant-isolated core.

---

## 10. Anti-patterns (do not)

- Let the UI or an agent become the integration layer (build the orchestrator/read-API seam first).
- Put an LLM/agent call inside projection or derivation code (kills determinism; agents emit
  events, they don't derive state).
- Let an agent write a projection or raw row directly (it must go through the validated command→event
  path).
- Fabricate an external format, or ship a recognizer without a real fixture.
- Guess a classification, speaker-ID, or legal conclusion silently (use evidence + confidence +
  "unknown"; route money/legal to humans).
- Put floats in domain money data (integer minor units / fixed-point; confidence is the only float).
- Advance a watermark in a different transaction from the writes it accounts for.
- Order domain data (especially votes/ledger) by timestamp alone.
- Add schema outside the numbered migration chain.
- Ship anything touching money, votes, tenant-isolation, schema, or compliance without cross-family
  review.
- Treat a green test as proof without confirming the test can go red on a seeded defect — above all
  for tenant isolation.

*Adapt every name to the code as it lands; keep every invariant.*
