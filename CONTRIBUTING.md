# Contributing

This project is built largely by AI coding sessions under a human owner. Read `CLAUDE.md` and
`Docs/PROJECT_OPERATING_MODEL.md` before contributing. Key rules:

## Workflow

- All work flows through a **task packet** in `Tasks/`. One ACTIVE at a time. No work without a
  packet that covers it.
- Branch `task/TASK-<ID>`; DRAFT PR while in progress; mark ready when the completion report is
  committed. **Human owner merges `main`.**
- Green gates before every push: TS `install → lint → typecheck → test`; Python `ruff → mypy →
  pytest`; plus the invariant suite and the secret/PII/audio guard.
- Every claim needs committed, independently verifiable evidence. Prove new checks can go **red** on
  a seeded defect.

## Fixture & anonymization policy (mandatory)

The domain involves real people's financial and personal data. Therefore:

- **Never commit real tenant data** — no real bank exports, invoices, resident rosters, addresses,
  governing docs with identifying content, or audio.
- **Fixtures are synthetic or anonymized.** Replace private identifiers with **stable
  placeholders** (`OWNER_001`, `VENDOR_ACME`, `ACCT_1001`) while keeping exact structure and value
  shapes so recognizers and golden tests remain faithful.
- **Every recognizer has ≥1 anonymized fixture and a golden test** asserting the full parsed output
  (`ARCHITECTURE.md` §7).
- Anonymize once, deterministically, so fixtures are reproducible; document the mapping method (not
  the mapping values) in the fixture's README.
- A CI guard blocks secrets, PII patterns, and raw audio on `main`. If the guard trips, do not
  bypass it — fix the data.

## Commits & docs

- Conventional commits. PRs carry a compliance/quality checklist.
- Keep docs synced with code **in the same PR** — if code and a canonical doc disagree, reconcile
  them together; never leave drift.
- New documents are classified in `Docs/DOCUMENT_MANIFEST.md` in the PR that introduces them.
- Consequential choices get a decision-log entry and, if architectural, an ADR.

## Compliance

- Never cross a boundary in `Docs/COMPLIANCE_BOUNDARIES.md` without a recorded human ruling.
- Tier-D actions (money movement, real-party comms, prod migrations, voiceprint) require explicit
  human approval every time.
- Gray area ⇒ stop and report.
