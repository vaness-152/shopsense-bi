from fastapi.testclient import TestClient
from sqlalchemy.exc import OperationalError

from app.db.session import engine
from app.main import app

client = TestClient(app)


def test_health():
    assert client.get("/api/v1/health").json() == {"status": "ok"}


def test_database_down_returns_503(monkeypatch):
    def fail():
        raise OperationalError("SELECT 1", {}, Exception("down"))
    monkeypatch.setattr(engine, "connect", fail)
    assert client.get("/api/v1/health/db").status_code == 503
