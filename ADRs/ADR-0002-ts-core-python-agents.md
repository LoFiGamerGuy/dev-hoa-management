# ADR-0002 — TypeScript core + Python AI/agent layer

- Status: Accepted
- Date: 2026-07-23
- Task: (pre-M0 foundation)
- Relates to: D15, `Docs/ARCHITECTURE.md` §2–§3

## Context

The reference charter pins a TypeScript monorepo. This product is heavily AI: four LLM agents,
Whisper-style transcription, and voiceprint speaker-ID. The richest ecosystem for LLM orchestration,
audio, and ML tooling is Python. We must choose a stack that keeps the event-sourced core's
determinism and strictness while not fighting the AI ecosystem.

## Decision

**TypeScript (strict) for the event-sourced core, API, and web; Python (typed) for the AI/agent
layer.** The core packages (`event-schema`, `domain-core`, `data-access`, `projections`,
`read-api`, `ingest`, `orchestrator`) and the apps stay in the TS monorepo, run directly under Node
in CI/tests. The Python layer (`services/agents/*`) is a **client of the typed read/command API** —
it never touches the database directly and never sits inside deterministic derivation code. Agent
outputs enter the system only as evidence-bearing events through the validated command path, so
replay stays deterministic even though the agents are not.

## Consequences

- **Easier:** best tool per job — TS strictness/determinism for the ledger, Python's ecosystem for
  LLMs/audio; the API boundary keeps the non-deterministic agents cleanly outside the deterministic
  core.
- **Harder:** two toolchains, two CI lanes (`eslint/tsc/vitest` and `ruff/mypy/pytest`), and a
  typed contract to maintain across the language boundary (generate/validate shared types from
  `event-schema`).
- **Locked in:** agents are API clients, not DB writers (D11); the language boundary is the read/
  command API.

## Alternatives considered

- **All TypeScript** — rejected: fights the AI/audio ecosystem; Whisper/voiceprint tooling is
  Python-centric.
- **Python-first (core + agents in Python)** — rejected: weaker guarantees for the strict,
  deterministic ledger core that is the project's trust anchor; TS strict mode + project references
  give stronger compile-time invariants there.
