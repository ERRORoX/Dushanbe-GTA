# DUSHANBE-GTA — Godot compatibility prototype

This folder contains an additional low-spec prototype for the Lenovo B570e-class target.

## Target
- Godot 3.5.3
- GLES2 renderer
- GDScript
- Procedural primitive geometry (no paid assets or API keys)
- Small district-scale test scene centered on the Ismaili Somoni monument / Dusti Square

## Run
1. Install Godot 3.5.3 Standard (not .NET).
2. Open this folder as a project by selecting `project.godot`.
3. Press F6/F5 to run `scenes/Main.tscn`.

Controls: WASD/arrows to move, mouse to look, Space to jump, Esc to release mouse.

## Free OpenStreetMap district extract

A no-key Python exporter is included at `tools/fetch_osm_district.py`. Run it from the repository root:

```bash
python3 tools/fetch_osm_district.py
```

It requests roads, building footprints, parks and water features around Dusti Square and writes `godot/data/dushanbe_district.json`. The output can then be committed/copied with the project and used offline. Network access is needed only to fetch/update the extract; the game does not need to contact Overpass while playing. Keep the OSM attribution and comply with the ODbL when redistributing the extract.

## Prototype limitations
Roads, buildings and trees are still procedural blockout geometry. The Ismaili Somoni memorial now has a detailed low-poly architectural assembly: terraced red-stone steps, tall rounded arch with gold inner trim, crown, raised-sceptre ruler statue and two reclining lions. The OSM exporter prepares real district geometry data, but the Godot scene does not yet import that JSON automatically. The statue and lions are stylized approximations, not photogrammetry or a finished sculpt. They establish scale, collision and third-person movement; they are not yet a surveyed 1:1 reconstruction or final art. OpenStreetMap import, detailed landmark modeling, vehicle handling, a more accurate sculpted statue/lions, OSM scene import and performance profiling are next.

The existing Unreal and browser projects at repository root are intentionally preserved.
