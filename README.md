# DUSHANBE-GTA

Open-world game project focused on a realistic, explorable district of Dushanbe, Tajikistan.

## Current direction

- **Engine:** Unreal Engine 5
- **Visual target:** realistic PBR environment
- **Scope:** one district around Dusti Square and the Ismaili Somoni monument
- **Geographic anchor:** 38.57393° N, 68.78536° E
- **Data policy:** free/open geodata and original game assets; no paid Google Maps or 2GIS API dependency

## Unreal project

Open `DushanbeGTA.uproject` with Unreal Engine 5. The repository includes a native C++ game module, editor/game targets, a third-person character, follow camera, basic keyboard/mouse controls, and a default game mode.

### Controls

- W/A/S/D or arrow keys — movement
- Mouse — camera
- Space — jump

## District roadmap

1. Import the central Dushanbe OpenStreetMap extract.
2. Generate roads, building footprints, sidewalks and district blocks.
3. Create original high-detail landmark and architecture assets.
4. Add vehicles, traffic, pedestrians, interactions and missions.
5. Tune realistic lighting, materials, collisions and performance.

See [Docs/DISTRICT_PLAN.md](Docs/DISTRICT_PLAN.md) for the production plan.

## Existing browser prototype

The earlier Three.js browser prototype remains in the repository under `index.html` and `src/`. It is preserved as a reference and fallback; the Unreal project is the new target.

## Open data

OpenStreetMap contributors: https://www.openstreetmap.org/copyright (ODbL). Any redistributed OSM-derived data must retain appropriate attribution and comply with the ODbL.

## Status

Unreal source scaffolding has been committed. The project has not yet been compiled or opened in Unreal Editor; the district world, meshes, vehicles and final realistic visuals remain in development.
