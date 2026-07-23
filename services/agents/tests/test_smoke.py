from hoa_agents import healthcheck


def test_healthcheck() -> None:
    assert healthcheck() == {"service": "hoa-agents", "ok": True}
