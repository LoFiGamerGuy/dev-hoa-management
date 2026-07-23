# ADR-0003 — Review topology (same-family + cross-family)

- Status: Accepted
- Date: 2026-07-23
- Task: (pre-M0 foundation)
- Relates to: D12, `AGENTS.md`, `Docs/PROJECT_OPERATING_MODEL.md` §6

## Context

The operating model relies on independent review to catch what an author (and an author's
same-vendor reviewer) cannot see. The reference projects found that a **cross-family** reviewer — a
model from a *different vendor* — repeatedly caught data-loss and determinism bugs a same-family
pass missed, because same-family reviewers share the author's blind spots. The human owner confirmed
a non-Claude model is available for this project.

## Decision

Use a **two-layer review topology**: a **same-family reviewer** (fresh-context Claude) plus a
**cross-family reviewer** (a non-Claude model). The cross-family review is **mandatory** for any
change touching money movement/financial classification, vote/motion tallying, tenant-isolation or
auth, the event schema or migrations, or a compliance boundary. Lower-risk changes may use
same-family review + adversarial verification, and the task packet states which level applies.
Reviewers never author the code they review and never push fixes; the human owner merges.

## Consequences

- **Easier:** correlated blind spots between author and reviewer are broken on the highest-risk
  changes; the audit-critical surfaces (money, votes, isolation) get an outside perspective.
- **Harder:** a second-vendor reviewer must be kept wired in and available; review latency on
  high-risk changes increases. Accepted as worth it.
- **Locked in:** the mandatory cross-family list above; reviewer/writer separation.

## Alternatives considered

- **Claude-only (same-family) + adversarial verification** — rejected as the default because the
  human confirmed a cross-family model is available and the domain is high-stakes; retained as the
  fallback if the cross-family reviewer is temporarily unavailable, with the gap logged.
- **Human-only review** — rejected: doesn't scale to the autonomous cadence and misses mechanical
  issues an automated reviewer catches; the human remains the final merge gate regardless.
