"""HOA agent layer (M0 baseline).

Empty-but-buildable per TASK-M0-001. Agents are clients of the typed read/command
API; no direct DB access, no LLM calls inside deterministic derivation. Real agents
arrive with their own task packets.
"""

__all__ = ["healthcheck"]


def healthcheck() -> dict[str, object]:
    """Trivial smoke function proving the package imports and is typed."""
    return {"service": "hoa-agents", "ok": True}
