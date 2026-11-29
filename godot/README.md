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

## Prototype limitations
The buildings, roads and monument are temporary procedural blockout geometry. They establish scale, collision and third-person movement; they are not yet a surveyed 1:1 reconstruction or final art. OpenStreetMap import, detailed landmark modeling, vehicle handling and performance profiling are next.

The existing Unreal and browser projects at repository root are intentionally preserved.
