from math import asin, cos, radians, sin, sqrt

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field


app = FastAPI(title="Transitzone API", version="0.1.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


class Stop(BaseModel):
    id: int
    name: str
    address: str
    latitude: float | None = None
    longitude: float | None = None


class PlanRequest(BaseModel):
    origin: Stop
    stops: list[Stop] = Field(default_factory=list)


class PlanResponse(BaseModel):
    ordered_stops: list[Stop]
    distance_km: float


def haversine_km(a: Stop, b: Stop) -> float:
    if a.latitude is None or a.longitude is None or b.latitude is None or b.longitude is None:
        return 0.0
    lat1, lon1, lat2, lon2 = map(radians, [a.latitude, a.longitude, b.latitude, b.longitude])
    dlat = lat2 - lat1
    dlon = lon2 - lon1
    value = sin(dlat / 2) ** 2 + cos(lat1) * cos(lat2) * sin(dlon / 2) ** 2
    return 6371.0 * 2 * asin(sqrt(value))


def nearest_neighbor(origin: Stop, stops: list[Stop]) -> tuple[list[Stop], float]:
    remaining = list(stops)
    ordered: list[Stop] = []
    current = origin
    total = 0.0

    while remaining:
        if any(stop.latitude is not None and stop.longitude is not None for stop in remaining):
            nearest = min(
                remaining,
                key=lambda stop: haversine_km(current, stop)
                if stop.latitude is not None and stop.longitude is not None
                else float("inf"),
            )
        else:
            nearest = remaining[0]

        distance = haversine_km(current, nearest)
        total += distance
        ordered.append(nearest)
        remaining.remove(nearest)
        current = nearest

    return ordered, round(total, 2)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/routes/plan", response_model=PlanResponse)
def plan_route(request: PlanRequest) -> PlanResponse:
    ordered, distance = nearest_neighbor(request.origin, request.stops)
    return PlanResponse(ordered_stops=ordered, distance_km=distance)
