# Ismoil Somoni Monument asset

## Current state

The scene currently uses a procedural, low-poly placeholder in `res://scripts/main.gd`.
It is **not** a scan or an exact reconstruction of the real monument. Its proportions have
been calibrated against published reference dimensions:

- overall memorial height (including the arch): approximately 43 m;
- bronze figure height: approximately 13 m;
- crown diameter: approximately 5 m.

These dimensions are documented by the Tajikistan tourism portal:
https://traveltajikistan.tj/en/monument-of-ismoil-somoni/

## Target asset

When a properly licensed model becomes available, place it in this folder:

- preferred: `ismoil_somoni.glb` (self-contained glTF 2.0);
- acceptable: `ismoil_somoni.gltf` with its referenced buffers and textures;
- source file: optional Blender `.blend`.

The model should include the arch, crown, statue, pedestal and both lions. Keep the origin
at ground level, front of the monument facing local `-Z`, and real-world scale
(1 Godot unit = 1 metre). Use separate low-complexity collision proxies rather than
triangle-mesh collision on the detailed render model.

## Accuracy and optimization targets

- Preserve the measured 43 m overall height and 13 m figure height.
- Keep the visible silhouette and major ornamental bands faithful to photo references.
- Use baked textures and a small number of materials.
- Provide a game-ready LOD or a reduced mesh for distant views.
- Target a modest polygon count and texture sizes suitable for Intel HD 3000-class hardware.

## Photogrammetry and rights

A genuine photogrammetry reconstruction needs many overlapping photographs from multiple
viewpoints, ideally covering the full object. A single frontal photograph cannot recover
the hidden sides or reliable depth.

Do not scrape or bundle photographs into a derivative 3D asset unless their licence and
the monument's applicable architectural/sculptural rights permit that use. Wikimedia Commons
flags this monument under a country-specific freedom-of-panorama restriction:
https://commons.wikimedia.org/wiki/Category:Ismoil_Somoni_monument_in_Dushanbe

The project must obtain permission or use a model whose creator explicitly grants the
necessary game-use rights. Record the creator, source URL, licence, attribution text and
any share-alike obligations here before adding the asset.

## Import

Godot 3.5.3 can import glTF 2.0 files placed in the project. After adding a licensed model,
open the project in Godot, allow the import to finish, inspect scale/materials, then instance
the imported scene in the memorial scene. Keep the procedural placeholder as a fallback
until the imported asset has been checked in-engine.
