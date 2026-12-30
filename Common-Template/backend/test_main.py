from fastapi.testclient import TestClient

from main import app


client = TestClient(app)


def test_health() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_plan_route() -> None:
    response = client.post(
        "/routes/plan",
        json={
            "origin": {"id": 0, "name": "Depot", "address": "Main Depot", "latitude": 28.6139, "longitude": 77.2090},
            "stops": [
                {"id": 1, "name": "Far", "address": "Far", "latitude": 28.5355, "longitude": 77.3910},
                {"id": 2, "name": "Near", "address": "Near", "latitude": 28.6127, "longitude": 77.2295},
            ],
        },
    )
    assert response.status_code == 200
    body = response.json()
    assert [stop["id"] for stop in body["ordered_stops"]] == [2, 1]
