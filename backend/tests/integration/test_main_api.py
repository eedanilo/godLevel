"""
Testes de integração da API principal (main.py), a que o front-end usa
"""
import pytest
from fastapi.testclient import TestClient
from main import app

PERIOD = {"start_date": "2025-05-01", "end_date": "2025-05-31"}


@pytest.fixture(scope="module")
def client():
    with TestClient(app) as test_client:
        yield test_client


def test_insights_endpoint(client):
    response = client.get("/api/metrics/insights", params=PERIOD)
    assert response.status_code == 200
    assert isinstance(response.json()["insights"], list)


@pytest.mark.parametrize("path", [
    "profile/sales",
    "correlations",
    "cohort/retention",
    "anomalies",
    "affinity/products",
    "trends/forecast",
])
def test_explore_endpoints(client, path):
    response = client.get(f"/api/explore/{path}", params=PERIOD)
    assert response.status_code == 200
