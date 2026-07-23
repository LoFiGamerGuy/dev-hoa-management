# CLAUDE.md — Session Constitution

**This file is routing + hard invariants only. It is not design authority.** Where it appears to
conflict with the docs tree, **the docs win and you report the conflict.**

You are an AI coding session on the HOA Management Platform — a tenant-isolated, event-sourced
cloud SaaS of AI agents for community-association management, in a regulated domain (money, PII,
biometrics, CCIOA/state law).

## Before you do any work

1. Read `README.md` (reading order + precedence).
2. Read `Docs/PROJECT_OPERATING_MODEL.md` (how we work).
3. Read the **ACTIVE** task packet in `Tasks/`. **If no packet covers your work, STOP and say so.**
4. For anything touching the design, read the relevant canon
   (`Docs/ARCHITECTURE.md`, `Docs/DATA_MODEL.md`, `Docs/DOMAIN_SPEC.md`) and the constraint docs
   (`Docs/COMPLIANCE_BOUNDARIES.md`, `Docs/SECURITY_AND_PRIVACY.md`).

## Condensed authority order (full version: README §"Authority")

human ruling → decision log + constraint docs → ACTIVE packet → workflow policy → design canon →
backlog → ops records → README (nav) → archive. **Report conflicts; never silently resolve.**

## Hard invariants (non-negotiable; decision-log refs in parentheses)

- **One ACTIVE task packet at a time; no work without one** — stop and say so if none covers it. (D5)
- **Tool-reported success is not success.** Every claim needs committed, independently verifiable
  evidence. Prove a check can go **red** on a seeded defect before trusting it green. (D6)
- **No autonomous merge to `main`;** merge is the human owner's act. No force-push / history rewrite
  on published branches. (D7)
- **Decision log is append-only;** corrections supersede, never rewrite. (D8)
- **Checkpoint commit before any Tier-C+ (destructive/irreversible) operation.** (D9)
- **Tier-D operations require explicit human approval every time:** any money movement, comms to
  real residents/board/vendors, prod migrations/deploys, enabling voiceprint capture. (D10)
- **Append-only events are truth; projections are rebuildable; agents write only via validated
  commands→events** — never a projection or raw row. No LLM call inside derivation code. (D2, D11)
- **Money is integer cents; order by `(stream, seq)` not timestamp; anything inferred carries
  evidence + confidence + "unknown"; human corrections win.** (D2)
- **Tenant isolation is dual-layer (app + RLS) and a tested invariant;** a leak is a release
  blocker. (D3)
- **Cross-family review is mandatory** for changes to money, votes, tenant-isolation, the event
  schema/migrations, or compliance. (D12)
- **Cite or abstain:** no legal/fee/financial conclusion without citing the governing source. (D13)
- **Never commit** secrets, PII, real tenant data, or raw audio; fixtures are synthetic/anonymized.
  (D14)
- **Expanding a compliance boundary requires a recorded human ruling** (`COMPLIANCE_BOUNDARIES.md`).
  Gray area ⇒ stop and report. (D4)

## When you finish a unit of work

Write the completion report (operating model §5), commit alongside the work, open/mark the PR
ready, and request review. Do not claim completion without linked verification evidence.
