"""
YatraSeva local dev backend.

This is a STUB server, not the real ML model. It exists so the Flutter app
has something real to talk to while you're developing, matching the exact
JSON contracts the app already expects:

  POST /predict          <- called from risk_zones_map_page.dart / ApiService
  POST /plan_route/       <- called from travel_plan_page.dart
  POST /update_location/  <- called from travel_plan_page.dart

Swap the placeholder logic (marked below) for your real trained model /
routing logic whenever it's ready. The request/response shapes are the
contract the Flutter side relies on -- keep those the same and everything
upstream keeps working.

Run:
    cd server
    pip install -r requirements.txt
    python app.py

By default this listens on 0.0.0.0:5000 so it's reachable from an Android
emulator (via 10.0.2.2), an iOS simulator (via localhost), or a real device
on the same Wi-Fi (via your machine's LAN IP).
"""

import math
import time

from flask import Flask, jsonify, request

app = Flask(__name__)

# Same zones as lib/travel_plan_page.dart / lib/risk_zones_map_page.dart,
# kept in sync so alerts line up with what's drawn on the map.
RISK_ZONES = [
    {"name": "Barpeta", "lat": 26.319310, "lon": 91.006941, "risk": "Severe Disaster/Crime", "radius_km": 15},
    {"name": "Guwahati", "lat": 26.115103, "lon": 91.703239, "risk": "Very High Organized Crime", "radius_km": 12},
    {"name": "Kaziranga", "lat": 26.525349, "lon": 92.992416, "risk": "High Disaster/Crime", "radius_km": 12},
    {"name": "Nagaon", "lat": 26.353940, "lon": 92.683770, "risk": "High Disaster/Crime", "radius_km": 10},
    {"name": "Haflong", "lat": 25.164780, "lon": 93.017440, "risk": "Medium Disaster/Crime", "radius_km": 10},
]


def haversine_km(lat1, lon1, lat2, lon2):
    r = 6371.0
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlmb = math.radians(lon2 - lon1)
    a = math.sin(dphi / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dlmb / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


def nearest_zone(lat, lon):
    best, best_d = None, float("inf")
    for z in RISK_ZONES:
        d = haversine_km(lat, lon, z["lat"], z["lon"])
        if d < best_d:
            best, best_d = z, d
    return best, best_d


@app.route("/predict", methods=["POST"])
def predict():
    data = request.get_json(force=True) or {}

    # --- PLACEHOLDER: replace with your real trained model's inference ---
    # Right now this just derives a fake, deterministic score from whatever
    # numeric-looking values were sent, so the endpoint is exercised
    # end-to-end without pretending to be a real prediction.
    numeric_vals = [v for v in data.values() if isinstance(v, (int, float))]
    raw_score = (sum(numeric_vals) % 100) if numeric_vals else 50
    risk_score = round(raw_score / 100, 2)
    risk_level = "high" if risk_score > 0.66 else "medium" if risk_score > 0.33 else "low"

    return jsonify({
        "risk_score": risk_score,
        "risk_level": risk_level,
        "note": "placeholder model - replace app.py:predict() with your real inference code",
    })


@app.route("/plan_route/", methods=["POST"])
def plan_route():
    data = request.get_json(force=True) or {}
    waypoints = data.get("waypoints", [])

    if len(waypoints) < 2:
        return jsonify({"error": "need at least 2 waypoints"}), 400

    # --- PLACEHOLDER: naive "safe route" ---
    # Real routing/rerouting-around-risk-zones logic should go here (e.g.
    # calling OSRM/GraphHopper with risk zones as avoid-polygons). For now
    # this just passes the waypoints through unchanged and flags any that
    # fall inside a known risk zone radius, so the app has a real 200
    # response and something concrete to show while you build the real
    # logic.
    flagged = []
    for wp in waypoints:
        zone, dist_km = nearest_zone(wp["lat"], wp["lon"])
        if zone and dist_km <= zone["radius_km"]:
            flagged.append({"near": zone["name"], "risk": zone["risk"], "distance_km": round(dist_km, 1)})

    total_km = sum(
        haversine_km(waypoints[i]["lat"], waypoints[i]["lon"], waypoints[i + 1]["lat"], waypoints[i + 1]["lon"])
        for i in range(len(waypoints) - 1)
    )

    return jsonify({
        "safe_route": waypoints,
        "route_summary": {
            "distance_km": round(total_km, 1),
            "flagged_zones": flagged,
            "note": "placeholder routing - replace app.py:plan_route() with real avoid-risk-zone logic",
        },
    })


@app.route("/update_location/", methods=["POST"])
def update_location():
    data = request.get_json(force=True) or {}
    lat, lon = data.get("lat"), data.get("lon")

    if lat is None or lon is None:
        return jsonify({"error": "lat/lon required"}), 400

    zone, dist_km = nearest_zone(lat, lon)
    if zone and dist_km <= zone["radius_km"]:
        return jsonify({
            "status": "ALERT",
            "alert_type": "risk_zone",
            "zone": zone["name"],
            "risk": zone["risk"],
            "distance_km": round(dist_km, 1),
        })

    return jsonify({"status": "OK", "timestamp": int(time.time())})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
