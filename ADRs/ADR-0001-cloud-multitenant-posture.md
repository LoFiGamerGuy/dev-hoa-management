# ADR-0001 — Cloud multi-tenant posture (re-instantiating the local-first charter)

- Status: Accepted
- Date: 2026-07-23
- Task: (pre-M0 foundation; recorded during initial synthesis)
- Relates to: D3, `Docs/ARCHITECTURE.md`, `Docs/DATA_MODEL.md`

## Context

The reference **Architecture & Engineering Charter** this project inherits is explicitly
*local-first*: SQLite in the OS app-data dir, no cloud account, no telemetry, no network calls
except explicit user-initiated ones, a single desktop UI. The HOA Management product, however, is
inherently a **multi-tenant cloud SaaS**: many associations/management companies, per-tenant
branding, subscriptions/billing, remote multi-party access (resident/board/manager/vendor), a
marketing site, and hosted sensitive data. The two postures are in direct tension. We must decide
which to build to, without losing the invariants that made the reference design trustworthy.

## Decision

Adopt a **tenant-isolated cloud-first** posture. Keep every trust-bearing invariant of the reference
charter (append-only events as truth, rebuildable projections, deterministic replay, the
transactional-watermark invariant, `(stream, seq)` ordering, integer money, evidence+confidence,
external-format discipline) and **invert only the deployment posture**: Postgres as the multi-tenant
system of record with a `tenant_id` on every row and **dual-layer isolation** (application scoping +
Postgres row-level security), encryption in transit and at rest, least-privilege credentials, and
explicit/logged network calls. "No silent side effects" survives as a discipline even though the
system is networked. Tenant isolation becomes a **tested, release-blocking invariant.**

## Consequences

- **Easier:** matches the real product; supports concurrent multi-party use and managed backups;
  isolation is enforced in two independent layers.
- **Harder:** multi-tenancy, auth, encryption, and data-residency obligations arrive early; the
  append-only log now tensions with deletion rights (an ADR on PII deletion strategy is owed before
  PII capture ships — see `SECURITY_AND_PRIVACY.md` §6).
- **Locked in:** Postgres + RLS as the isolation backstop; per-tenant partitioned event streams;
  isolation tests gate release.

## Alternatives considered

- **Local-first per charter** — rejected: doesn't match a multi-tenant SaaS; would be rebuilt.
- **Hybrid / cloud-agnostic core (run local OR cloud)** — rejected for now: real upfront abstraction
  cost to serve a single-tenant mode we don't need; revisit only if an on-prem enterprise tenant
  demands it.
