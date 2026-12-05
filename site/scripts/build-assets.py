"""Export the OpenSCAD catalog as binary STLs for preview and download."""
import ast
from concurrent.futures import ThreadPoolExecutor
import json
from math import cos, radians, sin
from pathlib import Path
import re
import struct
import subprocess
from tempfile import TemporaryDirectory

SITE = Path(__file__).resolve().parents[1]
DESKSHELF = SITE.parent / "deskshelf"
OUTPUT = SITE / "public" / "models"
TRIANGLE = struct.Struct("<12fH")

tree = ast.parse((DESKSHELF / "build.py").read_text())
manifest = {
    node.targets[0].id: ast.literal_eval(node.value)
    for node in tree.body
    if isinstance(node, ast.Assign)
    and isinstance(node.targets[0], ast.Name)
    and node.targets[0].id in {"MODELS", "PLATES"}
}
# The interactive A06 scene already assembles the locking cup, screw and
# colored tray from their individual meshes. Avoid rerendering the older cup
# and coarse threads into a duplicate assembly mesh on every clean build.
FEATURED_ASSEMBLY = {"accessories/a06"}
groups = {}
jobs = []
for folder, (source, entries) in manifest["MODELS"].items():
    directory = OUTPUT / folder
    directory.mkdir(parents=True, exist_ok=True)
    path = DESKSHELF / folder / source
    group = {"parts": [], "plates": [], "assembly": None}
    groups[folder] = group
    for entry in entries.split():
        name, _, part = entry.partition(":")
        group["parts"].append(name)
        jobs.append((path, part or name, directory / f"{name}.stl"))
    if folder not in FEATURED_ASSEMBLY and re.search(r'\bpart\s*==\s*"assembly"', path.read_text()):
        group["assembly"] = "preview_assembly"
        jobs.append((path, "assembly", directory / "preview_assembly.stl"))


def render(job):
    source, part, output = job
    if output.exists() and output.stat().st_mtime >= newest_source:
        return
    with TemporaryDirectory(dir=output.parent) as directory:
        scratch = Path(directory) / output.name
        try:
            subprocess.run(["openscad", "--export-format", "binstl", "-o", str(scratch),
                            "-D", f"part={json.dumps(part)}", str(source)],
                           capture_output=True, text=True, check=True)
        except subprocess.CalledProcessError as error:
            raise RuntimeError(f"{source} ({part}): {error.stderr}") from error
        scratch.replace(output)


def plate_mesh(directory, placements):
    """Place exported meshes at the same lower XY coordinates as build.py."""
    rotations = {
        0: (1, 0), 90: (0, 1), 180: (-1, 0), 270: (0, -1),
    }
    payload = bytearray()
    for placement in placements.split():
        name, angle, x, y = placement.split(",")
        theta = radians(float(angle))
        c, s = rotations.get(float(angle) % 360, (cos(theta), sin(theta)))

        def rotate(px, py, pz):
            return c * px - s * py, s * px + c * py, pz

        source = (directory / f"{name}.stl").read_bytes()
        faces = list(TRIANGLE.iter_unpack(source[84:]))
        vertices = [rotate(*face[i:i+3]) for face in faces for i in (3, 6, 9)]
        min_x, min_y, min_z = map(min, zip(*vertices))
        shift = float(x) - min_x, float(y) - min_y, -min_z
        for index, face in enumerate(faces):
            normal = rotate(*face[:3])
            triangle = [coord + delta for vertex in vertices[index*3:index*3+3]
                        for coord, delta in zip(vertex, shift)]
            payload.extend(TRIANGLE.pack(*normal, *triangle, face[-1]))
    header = b"DeskShelf print plate".ljust(80, b"\0")
    return header + struct.pack("<I", len(payload) // TRIANGLE.size) + payload


newest_source = max(path.stat().st_mtime for path in [DESKSHELF / "build.py", *DESKSHELF.rglob("*.scad")])
with ThreadPoolExecutor(max_workers=3) as pool:
    list(pool.map(render, jobs))
for (folder, name), placements in manifest["PLATES"].items():
    groups[folder]["plates"].append(name)
    directory = OUTPUT / folder
    (directory / f"{name}.stl").write_bytes(plate_mesh(directory, placements))
(OUTPUT / "catalog.json").write_text(json.dumps(groups, indent=2) + "\n")
print(f"Exported {len(jobs) + len(manifest['PLATES'])} models across {len(groups)} families.")
