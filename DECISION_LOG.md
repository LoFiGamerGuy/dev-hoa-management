# Decision Log

**Append-only.** Never edit an existing entry. Corrections arrive as new entries that supersede.
Any in-place modification of a line below is a review blocker. Format: `D<n> — <date> — <decision>
(<why> / <authority>)`.

---

- **D1 — 2026-07-23 — Project identity fixed.** The project is the HOA Management Platform: an
  auditable, tenant-isolated cloud SaaS of AI virtual agents (Virtual Manager, Accountant +
  Payables, Vendor Locator + Dispatch, Meeting Manager) for community-association management, seeded
  from the founder's concept notes + email. Vision sentence per `Docs/PROJECT_OPERATING_MODEL.md`
  §0. (Human ruling, session 2026-07-23.)

- **D2 — 2026-07-23 — Event-sourced core adopted.** Append-only events are the single source of
  truth; all read models are rebuildable projections; money is integer minor units; ordering is
  `(stream, seq)`; inferred data carries evidence + confidence + "unknown"; human corrections
  override and persist. Carried over from the reference architecture charter. (Design canon:
  `ARCHITECTURE.md`, `DATA_MODEL.md`.)

- **D3 — 2026-07-23 — Cloud multi-tenant, tenant-isolated posture.** The local-first charter is
  re-instantiated as a tenant-isolated cloud SaaS: Postgres system of record, `tenant_id` on every
  row, dual-layer isolation (app scoping + RLS), isolation as a tested release-blocking invariant.
  (Human decision this session; see `ADR-0001`.)

- **D4 — 2026-07-23 — Compliance boundary precedes features.** `COMPLIANCE_BOUNDARIES.md` is written
  before features; features are built inside it; the conservative defensible posture is default;
  expanding a boundary requires a recorded human ruling. (Operating model §; constraint doc.)

- **D5 — 2026-07-23 — One ACTIVE task packet at a time.** No work proceeds without an ACTIVE packet
  that covers it; the agent stops and reports rather than inventing scope. Parallelism only when
  demonstrably required, under strict file ownership / single-writer rules. (Operating model §4,
  §8.1.)

- **D6 — 2026-07-23 — Verification doctrine adopted.** Tool-reported success is not success; every
  claim needs committed, independently verifiable evidence; false-green is the enemy (prove a check
  can go red on a seeded defect). (Operating model §3.)

- **D7 — 2026-07-23 — Human owns merge.** No autonomous merges to `main`; no force-push / history
  rewrite on published branches. Merge is Ryan Gosnell's act. (Operating model §8.)

- **D8 — 2026-07-23 — Decision log is append-only.** Corrections supersede via new entries; never
  rewrite. (Operating model §7.1.)

- **D9 — 2026-07-23 — Checkpoint before risk.** A clean checkpoint commit precedes any Tier-C+
  (destructive/irreversible) operation. (Operating model §8, §9.)

- **D10 — 2026-07-23 — Tier-D requires human approval every time.** Money movement, comms to real
  residents/board/vendors, prod migrations/deploys, and enabling voiceprint capture require explicit
  human approval each time until earned down by recorded evidence + a ruling. (Operating model §9;
  `COMPLIANCE_BOUNDARIES.md`.)

- **D11 — 2026-07-23 — Agents are consumers, not a backdoor.** Agents read via the typed read API
  and change state only by emitting validated commands that become events; no agent writes a
  projection or raw row; no LLM/agent call sits inside projection/derivation code (replay stays
  deterministic). (`ARCHITECTURE.md` §3, §7.)

- **D12 — 2026-07-23 — Cross-family review available and mandatory for high-risk changes.** A
  non-Claude model performs independent review; it is required for changes to money, votes,
  tenant-isolation, event schema/migrations, or compliance. (Human confirmed availability this
  session; `AGENTS.md`.)

- **D13 — 2026-07-23 — Cite or abstain.** No agent states a legal/fee/financial conclusion without
  citing the governing source (CCIOA/statute/governing doc section); below-threshold or ungrounded
  conclusions route to a human. (`DOMAIN_SPEC.md`, `COMPLIANCE_BOUNDARIES.md`.)

- **D14 — 2026-07-23 — No sensitive data in the repo.** Never commit secrets, credentials, resident
  PII, financial records, or raw audio; fixtures are synthetic or anonymized; CI guards `main`.
  (`SECURITY_AND_PRIVACY.md`, `CONTRIBUTING.md`.)

- **D15 — 2026-07-23 — Stack: TS core + Python agent layer.** TypeScript (strict) monorepo for the
  event-sourced core, API, and web; Python (typed) service layer for AI/agents (LLM orchestration,
  Whisper, voiceprint), as a client of the typed API. (Human decision this session; see `ADR-0002`.)

- **D16 — 2026-07-23 — Colorado / CCIOA is the reference jurisdiction.** Legal grounding targets
  CCIOA + Colorado state/local law + per-association governing docs; other jurisdictions are out of
  scope until added by ADR. (Derived from the concept notes' "CCIOA" reference; `DOMAIN_SPEC.md`.)

- **D17 — 2026-07-23 — Platform-enforced merge discipline.** Adopt a repo PR template
  (`.github/PULL_REQUEST_TEMPLATE.md`), `CODEOWNERS`, and GitHub branch protection on `main`
  (`Docs/BRANCH_PROTECTION.md`) so "human owns merge / no autonomous merge / gates-green-before-merge
  / reviewer≠writer" are enforced by the platform, not only by convention. (Operating model §6, §8;
  human direction this session.)

- **D18 — 2026-07-23 — M1 delivered across two packets.** The M1 milestone in
  `IMPLEMENTATION_BACKLOG.md` is delivered as `TASK-M1-001` (auditable core: event store, migration
  0001 + RLS, `ledger_entries` projection, invariant suite, one anonymized ingest fixture) and
  `TASK-M1-002` (thin read-only Virtual-Manager read-seam proof, depends on M1-001). This split keeps
  each packet reviewable and is recorded here so the backlog and packets do not silently diverge.
  (Scoping decision this session; `Tasks/TASK-M1-001.md`.)
