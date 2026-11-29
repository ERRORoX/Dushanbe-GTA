# DUSHANBE-GTA — Unreal Engine 5 district plan

## Locked project direction

- Engine: Unreal Engine 5 (free to develop; Epic's published royalty terms apply to commercial releases).
- Visual target: realistic, physically based materials, dynamic lighting, detailed streets and architecture.
- Scope: one dense, explorable district around Dusti Square and the Ismaili Somoni monument.
- Geographic anchor: 38.57393 N, 68.78536 E.
- Data policy: free/open geodata only; no paid Google Maps or 2GIS API dependency.

## District production pipeline

1. Export a bounded OpenStreetMap extract for the district (roads, building footprints, land use and named POIs).
2. Preserve OSM attribution and comply with ODbL when distributing derived database extracts.
3. Convert geographic coordinates to a local metric coordinate system around the monument.
4. Generate road splines, sidewalks, building footprints and block meshes.
5. Replace priority landmarks with original, independently authored high-detail meshes and PBR materials.
6. Add collision, navigation, street props, traffic lanes and pedestrian routes.
7. Profile Nanite/Lumen and scalable settings on the target PC before expanding the district.

## Current Unreal foundation

- Native C++ Unreal project descriptor and game/editor targets.
- Third-person character with spring-arm camera.
- Keyboard/mouse movement and jump mappings.
- Game mode selecting the custom character.

## Important status

The repository's previous browser prototype is intentionally preserved. Unreal is being added as a separate project foundation, not substituted by deleting the web files. The district map, assets, vehicle system, traffic and final lighting still need to be built and tested inside Unreal Editor.
