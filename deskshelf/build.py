#!/usr/bin/env python3
"""Regenerate DeskShelf STL exports from the original OpenSCAD sources."""
import argparse
import math
from pathlib import Path
import shutil
import subprocess
import tempfile

import trimesh

ROOT = Path(__file__).resolve().parent
# Directory: (source, export names or output-name:part-name overrides).
MODELS = {
    'foundation/rail-v1': ('desk_rail.scad', 'support clamp_top clamp_bottom front_foot spacer2 spacer4 fit_test'),
    'foundation/clamp': ('desk_rail_clamp.scad', 'desk_clamp knob:clamp_knob'),
    'accessories/v2': ('accessories.scad', 'arm_rear arm_front arm_lower dock_rear dock_front dock_lower spacer2 spacer4 spacer6 cable_comb runner runner_cap drawer'),
    'archive/accessories-v1': ('accessories.scad', 'cable_comb dock_hanger headphone_hook drawer_runner drawer'),
    'archive/shelf-v1': ('shelf.scad', 'frame plate test'),
    'archive/laptop-v1': ('dual_laptop_stand.scad', 'dual_laptop_stand_pair:pair'),
    'archive/laptop-v2': ('dual_laptop_stand_v2.scad', 'dual_laptop_stand_v2_pair:pair dual_laptop_stand_v2_bars:bars'),
    'archive/laptop-v3': ('elitebook_dual_stand.scad', 'elitebook_rear_pair:rear_pair elitebook_front_pair:front_pair elitebook_slot_test:slot_test'),
    'archive/laptop-v4': ('elitebook_v4.scad', 'rear front spacer slot_test cable_clip dock_saddle'),
    'archive/laptop-v5': ('elitebook_v5.scad', 'rear front spacer slot_test cable_clip dock_saddle'),
    'archive/laptop-v7': ('elitebook_v7.scad', 'base rear_base rear_top front_top spacer cable_clip dock_saddle'),
    'archive/laptop-v8': ('lugged_v8.scad', 'rear middle front spacer2 spacer4 clip hanger test'),
}
# Each placement: part, rotation around print Z in degrees, lower X and Y.
PLATES = {
    ('foundation/rail-v1', 'foundation_plate'): 'support,0,0,0 support,90,128,0 support,180,92.725,128 support,270,0,92.725',
    ('foundation/rail-v1', 'laptop_plate'): 'clamp_top,0,0,0 clamp_top,90,140,0 clamp_bottom,90,109,68 clamp_bottom,90,90,68 front_foot,90,0,140 front_foot,90,0,68 spacer2,90,128,182 spacer2,0,128,140',
    ('archive/laptop-v7', 'one_plate'): 'rear_top,0,3,3 rear_top,0,3,69 dock_saddle,0,67,3 dock_saddle,0,67,32 rear_base,90,3,135 rear_base,90,31,135 front_top,0,67,61 front_top,0,105,61 base,0,159,3 base,0,159,32 spacer,90,143,61 spacer,90,174,61 spacer,90,67,99 spacer,90,67,134 cable_clip,90,67,169 cable_clip,90,67,191',
    ('archive/laptop-v8', 'one_plate'): 'rear,90,3,3 front,90,128,3 rear,90,3,75 middle,90,128,62 middle,90,128,106 front,90,3,147 hanger,90,79,150 clip,90,129.225,150 clip,90,170.4493,150 hanger,90,79,180.45 spacer2,90,129.225,180.45 spacer2,90,163.225,180.45',
}


def mesh_at_origin(path):
    mesh = trimesh.load(path, force='mesh')
    mesh.apply_translation(-mesh.bounds[0])
    return mesh


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--current', action='store_true')
    parser.add_argument('--force', action='store_true')
    parser.add_argument('--openscad', default=shutil.which('openscad') or 'openscad')
    args = parser.parse_args()
    for folder, (source, exports) in MODELS.items():
        if args.current and folder.startswith('archive/'):
            continue
        directory = ROOT / folder
        for entry in exports.split():
            output, _, part = entry.partition(':')
            target = directory / (output + '.stl')
            if target.exists() and not args.force:
                continue
            with tempfile.TemporaryDirectory() as temp:
                raw = Path(temp) / 'part.stl'
                subprocess.run([args.openscad, '-o', str(raw), '-D', f'part="{part or output}"', str(directory / source)], check=True)
                mesh_at_origin(raw).export(target)
                print(target.relative_to(ROOT))
    for (folder, name), placements in PLATES.items():
        if args.current and folder.startswith('archive/'):
            continue
        directory = ROOT / folder
        target = directory / (name + '.stl')
        if target.exists() and not args.force:
            continue
        meshes = []
        for entry in placements.split():
            part, angle, x, y = entry.split(',')
            mesh = mesh_at_origin(directory / (part + '.stl'))
            mesh.apply_transform(trimesh.transformations.rotation_matrix(math.radians(float(angle)), [0, 0, 1]))
            mesh.apply_translation(-mesh.bounds[0])
            mesh.apply_translation([float(x), float(y), 0])
            meshes.append(mesh)
        trimesh.util.concatenate(meshes).export(target)
        print(target.relative_to(ROOT))


if __name__ == '__main__':
    main()
