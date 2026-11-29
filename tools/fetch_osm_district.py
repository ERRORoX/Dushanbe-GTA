#!/usr/bin/env python3
"""Download a small OSM extract and project it to local meter coordinates.

Usage:
  python3 tools/fetch_osm_district.py
  python3 tools/fetch_osm_district.py --output godot/data/dushanbe_district.json

The resulting file is intended to be committed or copied into godot/data so the
game can use the map offline. No API key or paid service is required.
"""
import argparse
import json
import math
import os
import time
import urllib.error
import urllib.request
import urllib.parse

SOUTH, WEST, NORTH, EAST = 38.5665, 68.7760, 38.5815, 68.7955
CENTER_LAT, CENTER_LON = 38.57393, 68.78536
ENDPOINTS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
]

QUERY = f"""[out:json][timeout:90];
(
  way["highway"~"^(motorway|trunk|primary|secondary|tertiary|residential|living_street|unclassified|service)$"]({SOUTH},{WEST},{NORTH},{EAST});
  way["building"]({SOUTH},{WEST},{NORTH},{EAST});
  way["leisure"~"^(park|garden|playground)$"]({SOUTH},{WEST},{NORTH},{EAST});
  way["natural"="water"]({SOUTH},{WEST},{NORTH},{EAST});
);
out body geom;
"""

def project(lat, lon):
    """Local equirectangular meters; x=east, y=north."""
    x = math.radians(lon - CENTER_LON) * 6378137.0 * math.cos(math.radians(CENTER_LAT))
    y = math.radians(lat - CENTER_LAT) * 6378137.0
    return [round(x, 2), round(y, 2)]

def fetch():
    body = urllib.parse.urlencode({"data": QUERY}).encode("utf-8")
    last_error = None
    for endpoint in ENDPOINTS:
        request = urllib.request.Request(
            endpoint,
            data=body,
            headers={
                "Content-Type": "application/x-www-form-urlencoded",
                "User-Agent": "DUSHANBE-GTA-open-map-builder/1.0 (educational game project)",
            },
            method="POST",
        )
        try:
            with urllib.request.urlopen(request, timeout=110) as response:
                return json.loads(response.read().decode("utf-8"))
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as exc:
            last_error = exc
            time.sleep(1)
    raise RuntimeError(f"All Overpass endpoints failed: {last_error}")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", default="godot/data/dushanbe_district.json")
    args = parser.parse_args()
    data = fetch()
    features = []
    for element in data.get("elements", []):
        tags = element.get("tags", {})
        geometry = element.get("geometry", [])
        coords = [project(point["lat"], point["lon"]) for point in geometry]
        if len(coords) < 2:
            continue
        if "building" in tags or tags.get("leisure") or tags.get("natural") == "water":
            if len(coords) >= 3:
                if coords[0] != coords[-1]:
                    coords.append(coords[0])
                geometry_type = "Polygon"
                coordinates = [coords]
            else:
                continue
        elif "highway" in tags:
            geometry_type = "LineString"
            coordinates = coords
        else:
            continue
        features.append({
            "type": "Feature",
            "id": int(element["id"]),
            "geometry": {"type": geometry_type, "coordinates": coordinates},
            "properties": {
                "kind": "building" if "building" in tags else (
                    "road" if "highway" in tags else tags.get("leisure", tags.get("natural", "area"))
                ),
                "name": tags.get("name", ""),
                "highway": tags.get("highway", ""),
                "building": tags.get("building", ""),
                "levels": tags.get("building:levels", ""),
                "tags": tags,
            },
        })
    output = {
        "type": "FeatureCollection",
        "source": "© OpenStreetMap contributors",
        "license": "Open Database License (ODbL)",
        "center": {"lat": CENTER_LAT, "lon": CENTER_LON},
        "bbox": [SOUTH, WEST, NORTH, EAST],
        "features": features,
    }
    os.makedirs(os.path.dirname(args.output) or ".", exist_ok=True)
    with open(args.output, "w", encoding="utf-8") as file:
        json.dump(output, file, ensure_ascii=False, separators=(",", ":"))
    print(f"Saved {len(features)} OSM features to {args.output}")
    print("Coordinates are local meters relative to the Ismaili Somoni monument.")
    print("Attribution required: © OpenStreetMap contributors (ODbL).")

if __name__ == "__main__":
    main()
