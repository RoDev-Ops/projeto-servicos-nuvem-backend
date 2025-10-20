import pytest
from fastapi.testclient import TestClient
from main import app

@pytest.fixture
def client():
    """Fixture que fornece o cliente de teste"""
    return TestClient(app)

def test_read_root(client: TestClient):
    """Testa se o endpoint raiz retorna OK para verificação de saúde"""
    response = client.get("/")
    assert response.status_code == 200
    assert response.json() == {"message": "OK"}

