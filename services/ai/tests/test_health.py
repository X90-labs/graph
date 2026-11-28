from fastapi.testclient import TestClient

from graph_ai.main import app

client = TestClient(app)


def test_index():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json() == {"service": "graph-ai"}


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"service": "graph-ai", "status": "ok"}


def test_openapi_and_docs():
    docs = client.get("/docs")
    assert docs.status_code == 200
    assert f"{app.root_path}/openapi.json" in docs.text

    spec = client.get(f"{app.root_path}/openapi.json")
    assert spec.status_code == 200
    assert "/health" in spec.json()["paths"]
