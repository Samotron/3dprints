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
    'accessories/a06': ('compact.scad', 'bridge foot hub front_left front_right rear_arm cup40 cup40_lock screw40 cap40 collar40 ball40 pin_long pin_hub40 pin_arm rail_test thread_test40'),
    'accessories/gridfinity': ('gridfinity.scad', 'baseplate clip_adapter catchall cable_tray phone_stand headphone_stand notebook_rack'),
    'accessories/keyed': ('rail_accessories.scad', 'controller_cradle tablet_stand speaker_platform bookend pencil_cup sticky_note_tray document_holder side_document_holder watch_stand earbud_tray charger_puck_tray cup_holder coaster glasses_tray photo_holder nut_mount led_puck_tray cable_organizer'),
    'accessories/hue-enhet': ('hue_enhet.scad', 'mount_clip mount_pad cable_clip fit_gauge utility_hook tie_anchor label_holder photo_holder ball_photo_holder ball_photo_end corner_guide upright_clip'),
    'accessories/bolt-on': ('bolt_on.scad', 'bolt_adapter utility_deck bolt_gridfinity supported_platform cable_drop_base cable_drop cable_winder power_brick_cradle rail_stop drawing_tablet_cradle stylus_rest cable_parking_strip ruler_rack'),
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
