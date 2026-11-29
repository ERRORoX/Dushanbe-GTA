# DUSHANBE-GTA

An open-world game project focused on a playable district of Dushanbe, Tajikistan, centered on Dusti Square and the Ismaili Somoni monument.

## Active low-spec development target

The primary compatibility prototype is now **Godot 3.5.3 + GLES2**, added under `godot/` for older hardware such as the Lenovo B570e-class laptop (Core i5-2540M, 8 GB RAM, Intel HD 3000-class graphics).

- Engine: Godot 3.5.3 Standard
- Renderer: GLES2
- Language: GDScript
- Scene: `godot/scenes/Main.tscn`
- Controls: WASD / arrows, mouse camera, Space to jump, Esc to release mouse
- Assets and data: free/open sources only; no paid map API or required API key

Open the `godot` folder as a project in Godot 3.5.3 and run the main scene. See [godot/README.md](godot/README.md).

## Project structure

- `godot/` — low-spec third-person district prototype; current development target.
- `DushanbeGTA.uproject`, `Source/`, `Config/` — earlier Unreal Engine experiment, preserved but not the target for the Lenovo B570e.
- `index.html`, `src/` — original Three.js browser prototype, preserved as a reference/fallback.
- `Docs/DISTRICT_PLAN.md` — district scope and roadmap.

## World scope

- Geographic anchor: 38.57393° N, 68.78536° E.
- Starting area: Dusti Square / Ismaili Somoni monument.
- Scale: one compact district, expanded only after performance testing.
- Target: detailed, optimized third-person city gameplay; visual fidelity must remain appropriate for the target hardware.

## Development roadmap

1. Stabilize movement, camera, collisions and frame rate on the target laptop.
2. Replace blockout geometry with a measured district layout based on OpenStreetMap.
3. Build the Ismaili Somoni monument and representative architecture as original optimized assets.
4. Add a drivable vehicle and basic traffic.
5. Add pedestrians, interactions, missions, sound and environmental polish.

## Open data

OpenStreetMap contributors: https://www.openstreetmap.org/copyright (ODbL). Retain attribution and comply with the ODbL when distributing derived data.

## Status

The Godot project scaffold and procedural district blockout are committed. The project has **not** yet been run on the user's laptop or verified in the Godot editor. The generated city geometry is a first playable-layout target, not a final 1:1 surveyed reconstruction.
