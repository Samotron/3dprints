"""Export the current OpenSCAD catalog as binary STLs for preview and download."""
import ast
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess

SITE = Path(__file__).resolve().parents[1]
DESKSHELF = SITE.parent / "deskshelf"
OUTPUT = SITE / "public" / "models"

tree = ast.parse((DESKSHELF / "build.py").read_text())
models = next(ast.literal_eval(node.value) for node in tree.body
              if isinstance(node, ast.Assign)
              and any(isinstance(name, ast.Name) and name.id == "MODELS" for name in node.targets))
groups = {}
jobs = []
for folder, (source, entries) in models.items():
    if folder.startswith("archive/"):
        continue
    directory = OUTPUT / folder
    directory.mkdir(parents=True, exist_ok=True)
    groups[folder] = []
    for entry in entries.split():
        name, _, part = entry.partition(":")
        groups[folder].append(name)
        jobs.append((DESKSHELF / folder / source, part or name, directory / f"{name}.stl"))


def render(job):
    source, part, output = job
    if output.exists() and output.stat().st_mtime >= newest_source:
        return
    scratch = output.with_suffix(".tmp.stl")
    try:
        subprocess.run(["openscad", "--export-format", "binstl", "-o", str(scratch),
                        "-D", f"part={json.dumps(part)}", str(source)],
                       capture_output=True, text=True, check=True)
        scratch.replace(output)
    except subprocess.CalledProcessError as error:
        raise RuntimeError(f"{source} ({part}): {error.stderr}") from error
    finally:
        scratch.unlink(missing_ok=True)


newest_source = max(path.stat().st_mtime for path in DESKSHELF.rglob("*.scad"))
with ThreadPoolExecutor(max_workers=3) as pool:
    list(pool.map(render, jobs))
(OUTPUT / "catalog.json").write_text(json.dumps(groups, indent=2) + "\n")
print(f"Exported {len(jobs)} parts across {len(groups)} groups.")
