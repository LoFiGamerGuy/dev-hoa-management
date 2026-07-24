<!--
  PR template — HOA Management Platform.
  This checklist operationalizes the operating model's non-negotiables (§13) and the reviewer
  doctrine (AGENTS.md). Do not delete sections; check every box or write N/A with a reason.
-->

## Task packet
- Packet: `Tasks/TASK-____.md`  (Status must be ACTIVE for feature work)
- Milestone: `M_`  ·  Change tier (A/B/C/D): `_`

## What this PR does
<!-- One paragraph. What it proves or produces, tied to the packet's Goal. -->

## Acceptance criteria → evidence
<!-- List each acceptance criterion from the packet and link the committed evidence
     (CI run, test output, diff, screenshot, exported ledger/projection rows). -->
- [ ] AC-1 — evidence:
- [ ] AC-2 — evidence:
- [ ] AC-3 — evidence:

## Verification (operating model §3 — tool-reported success is not success)
- [ ] Gates green in CI: TS `lint · typecheck · test`; Python `ruff · mypy · pytest`; sensitive-data guard
- [ ] Completion report committed (`Tasks/TASK-____-completion.md`)
- [ ] Every new check was demonstrated to go **red** on a seeded defect (no false-green) — link:
- [ ] Evidence is committed/durable (nothing depends on uncommitted artifacts)

## Invariants & domain safety (check all that apply; N/A if untouched)
- [ ] Append-only events unchanged as source of truth; projections remain rebuildable
- [ ] Agents write only via validated commands→events (no projection/raw-row writes; no LLM in derivation)
- [ ] Money is integer minor units; ordering is `(stream, seq)`; inferred data carries evidence+confidence+"unknown"
- [ ] **Tenant isolation** preserved and tested (app + RLS); `tenant_isolation` test passes and can go red
- [ ] Schema change (if any) is a numbered forward-only migration + updates `DATA_MODEL.md` in this PR

## Compliance & security (see COMPLIANCE_BOUNDARIES.md, SECURITY_AND_PRIVACY.md)
- [ ] No compliance boundary crossed without a recorded human ruling (`DECISION_LOG.md`)
- [ ] No Tier-D action performed without explicit human approval (money movement, real-party comms, prod migration, voiceprint)
- [ ] Any legal/fee/financial conclusion cites its governing source (or returns "unknown")
- [ ] No secrets, PII, real tenant data, or raw audio committed; fixtures synthetic/anonymized

## Records hygiene
- [ ] `DECISION_LOG.md` appended (not edited) if a decision was made
- [ ] `Docs/DOCUMENT_MANIFEST.md` updated for any new document
- [ ] ADR added under `ADRs/` for any non-trivial architecture choice
- [ ] Docs synced with code **in this PR** (no drift)

## Review
- [ ] Same-family review requested
- [ ] **Cross-family review** requested/completed — **MANDATORY** if this PR touches money, votes,
      tenant-isolation/auth, event schema/migrations, or a compliance boundary
- [ ] Reviewer ≠ author; reviewer did not push fixes

<!-- Reminder: merge to `main` is the human owner's act. Do not self-merge. -->
