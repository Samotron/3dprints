# DeskShelf

Original modular desktop rail system and its design history. Inspired by the idea of a wooden-dowel accessory rail, not a copy of any commercial STL pack.

## Current system

- Two 21 mm oak dowels, 1190 mm long, at 70 mm centres.
- Rail centre height 74.5 mm; top of timber 85 mm above desktop.
- Four freestanding supports, rubber feet; optional 30 mm setback from the rear desk edge.
- Flashforge Adventurer 5M, 220 mm cubic build volume; PETG recommended.
- Print the fit test before the foundation. Check actual dowel diameter and adjust bore clearance as needed.

| Directory | Purpose |
|---|---|
| `foundation/rail-v1/` | Current two-rail support, fit test and original open-laptop add-on |
| `foundation/clamp/` | Optional desk clamp for a 40 mm desktop (metal M8 bolt); not required for initial build |
| `accessories/v2/` | A01 front laptop stand, A02 perpendicular closed-laptop dock and cable comb, A03 front-opening drawer |
| `archive/` | Earlier standalone laptop stands (V1–V5, V7–V8), four-rail shelf and first accessory designs |

Start with `foundation/rail-v1/README.txt`, then `accessories/v2/README.txt`. Archived versions use different rail diameters or layouts and should not be assumed compatible. V6 was a concept, not a released CAD model. A fully printed clamp screw was discussed, not implemented.

## Build STLs

Install OpenSCAD and Python 3, then `python -m pip install numpy trimesh`. Run `python build.py` from this directory (or `python deskshelf/build.py` from the repository root). Use `--current` to export only the foundation, optional clamp and V2 accessories. Use `--force` to replace existing meshes. The script regenerates individual models and reconstructs the packed plate layouts from saved placements; generated STL bytes can differ with OpenSCAD version and triangulation.

## Validation and use

Prototype only. Previous mesh checks do not establish mechanical strength. No physical load/fit tests or slicer material estimates have been completed. Use padded contact surfaces, positive mechanical retention on heavy mounts, front feet on projecting laptop mounts, and test with dummy loads before installing electronics. Keep vents and connectors clear. Do not use a system that rocks, shifts, cracks or tips. Inspect supports/bridging and actual build-plate margins in the slicer. The user's desk photo is intentionally excluded.
