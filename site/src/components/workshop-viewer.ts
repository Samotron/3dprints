import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { STLLoader } from 'three/addons/loaders/STLLoader.js';
import { readPlate, savePlate } from './plate-selection';

type Part = { folder: string; name: string };
type Vector = [number, number, number];
type Model = Part & { position?: Vector; rotation?: Vector; color?: number };
type Assembly = {
  title: string;
  models: Model[];
  rails?: boolean;
  shelf?: boolean;
  layout?: boolean;
  printLayout?: boolean;
  printParts?: Part[];
};
type CatalogGroup = { parts: string[]; plates: string[]; assembly: string | null };

const a06 = 'accessories/a06';
const bolt = 'accessories/bolt-on';
const grid = 'accessories/gridfinity';
const hue = 'accessories/hue-enhet';
const quarter = Math.PI / 2;
const plywood = 0xc8955b;
const orange = 0xf38b58;
const graphite = 0x4f6381;
const bridges = (positions: number[]): Model[] => positions.flatMap(y => [
  { folder: a06, name: 'bridge', position: [0, y, 0], rotation: [-quarter, 0, 0] },
  { folder: a06, name: 'foot', position: [125, y, 0] },
]);
const assemblies: Record<string, Assembly> = {
  gridfinity: {
    title: '5×5 Gridfinity on two oak rails',
    rails: true,
    models: [
      ...bridges([-63, 63]),
      ...[-63, 63].map((y): Model => ({
        folder: grid, name: 'clip_adapter',
        position: [-12, y - 21, 101.8], rotation: [-quarter, 0, 0], color: orange,
      })),
      { folder: grid, name: 'baseplate', position: [65, 0, 101], color: 0x87b1c0 },
    ],
  },
  drawing: {
    title: '15° drawing-tablet cradle assembly',
    rails: true,
    models: [
      ...bridges([-63, 63]),
      ...[-63, 63].flatMap((y): Model[] => [
        { folder: bolt, name: 'bolt_adapter', position: [-12, y - 21, 101.8], rotation: [-quarter, 0, 0], color: orange },
        { folder: bolt, name: 'drawing_tablet_cradle', position: [0, y, 101], color: 0x87b1c0 },
      ]),
    ],
  },
  laptop: {
    title: 'A06 laptop mount with printed locking screw',
    rails: true,
    models: [
      ...bridges([0]),
      { folder: a06, name: 'cup40_lock', position: [125, 0, 91] },
      { folder: a06, name: 'collar40', position: [125, 0, 113.16], color: orange },
      { folder: a06, name: 'screw40', position: [164, 0, 106.52], rotation: [0, -quarter, 0], color: orange },
      { folder: a06, name: 'cap40', position: [125, 0, 139], rotation: [Math.PI, 0, 0] },
      { folder: a06, name: 'ball40', position: [125, 0, 175], rotation: [Math.PI, 0, 0] },
      { folder: a06, name: 'hub', position: [125, 0, 161.4] },
      ...[50, -50, 130, -130].map((angle): Model => ({
        folder: a06,
        name: angle === 50 ? 'front_left' : angle === -50 ? 'front_right' : 'rear_arm',
        position: [125, 0, 161.4],
        rotation: [0, 0, THREE.MathUtils.degToRad(angle)],
        color: 0x87b1c0,
      })),
    ],
  },
  enhet: {
    title: 'Hue mounting hardware on an illustrative shelf edge',
    shelf: true,
    models: [
      ...[-13.5, 13.5].map((y): Model => ({
        folder: hue, name: 'mount_clip', position: [-3, y - 12, 0], rotation: [-quarter, 0, 0], color: orange,
      })),
      { folder: hue, name: 'mount_pad', position: [0, 0, -7], color: graphite },
      { folder: hue, name: 'cable_clip', position: [-3, 45 - 5, 0], rotation: [-quarter, 0, 0], color: orange },
    ],
  },
};
const groupLabels: Record<string, string> = {
  'foundation/rail-v1': 'Rail foundation',
  'foundation/clamp': 'Desk clamp',
  'accessories/v2': 'Original rail accessories',
  [a06]: 'A06 laptop mount',
  [grid]: 'Gridfinity and keyed storage',
  'accessories/keyed': 'Keyed accessory pack',
  [bolt]: 'Bolt-on accessories',
  [hue]: 'ENHET clips and Hue Play',
};
const labels: Record<string, string> = {
  cap40: 'Ball retaining cap',
  collar40: 'Threaded ball collar',
  cup40: 'Ball socket cup',
  cup40_lock: 'Locking ball socket cup',
  screw40: 'Printed thumb screw',
  ball40: '40 mm ball',
  bolt_gridfinity: 'Bolt-on 5×5 Gridfinity plate',
  clip_adapter: 'Keyed hook',
  baseplate: '5×5 Gridfinity plate',
  one_plate: 'Packed print plate',
};
const label = (name: string) => labels[name] ?? name.replace(/_/g, ' ').replace(/^./, c => c.toUpperCase());

function familyLabel(folder: string) {
  const name = groupLabels[folder] ?? folder.split('/').at(-1)!
    .replace(/[-_]/g, ' ').replace(/^./, c => c.toUpperCase());
  return folder.startsWith('archive/') ? `${name} (archive)` : name;
}

function layoutParts(meshes: THREE.Mesh[]) {
  const columns = Math.ceil(Math.sqrt(meshes.length));
  const gutter = 18;
  const bounds = meshes.map(mesh => {
    mesh.geometry.computeBoundingBox();
    return mesh.geometry.boundingBox!;
  });
  let y = 0;
  for (let start = 0; start < meshes.length; start += columns) {
    let x = 0;
    let rowDepth = 0;
    for (let i = start; i < Math.min(start + columns, meshes.length); i++) {
      const { min, max } = bounds[i];
      meshes[i].position.set(x - min.x, y - min.y, -min.z);
      x += max.x - min.x + gutter;
      rowDepth = Math.max(rowDepth, max.y - min.y);
    }
    y += rowDepth + gutter;
  }
}

export async function startWorkshop(root: HTMLElement) {
  const sceneHost = root.querySelector<HTMLElement>('[data-scene]')!;
  const title = root.querySelector<HTMLElement>('[data-view-title]')!;
  const status = root.querySelector<HTMLElement>('[data-view-status]')!;
  const assemblySelect = root.querySelector<HTMLSelectElement>('[data-assembly]')!;
  const assemblyParts = root.querySelector<HTMLDetailsElement>('[data-assembly-parts]')!;
  const assemblyList = root.querySelector<HTMLUListElement>('[data-assembly-list]')!;
  const filter = root.querySelector<HTMLInputElement>('[data-filter]')!;
  const catalog = root.querySelector<HTMLElement>('[data-catalog]')!;
  const modelRoot = root.dataset.modelRoot!;
  const views = new Map(Object.entries(assemblies));
  function addView(group: string, value: string, view: Assembly, name = view.title) {
    views.set(value, view);
    root.querySelector(`[data-${group}]`)!.append(new Option(name, value));
  }
  for (const [key, view] of Object.entries(assemblies)) addView('featured', key, view);
  const url = ({ folder, name }: Part) => `${modelRoot}${folder}/${name}.stl`;
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(36, 1, 0.1, 5000);
  const content = new THREE.Group();
  content.rotation.x = -quarter;
  scene.add(content);
  scene.add(new THREE.HemisphereLight(0xf6f8fe, 0x94a4b6, 2.2));
  const key = new THREE.DirectionalLight(0xffffff, 2.7);
  key.position.set(200, 320, 160);
  scene.add(key);
  const fill = new THREE.DirectionalLight(0xb8cff7, 1.2);
  fill.position.set(-200, 100, -100);
  scene.add(fill);

  let renderer: THREE.WebGLRenderer | undefined;
  let controls: OrbitControls | undefined;
  try {
    renderer = new THREE.WebGLRenderer({ alpha: true, antialias: true });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    sceneHost.append(renderer.domElement);
    controls = new OrbitControls(camera, renderer.domElement);
    controls.addEventListener('change', draw);
    new ResizeObserver(resize).observe(sceneHost);
  } catch {
    status.textContent = '3D preview requires WebGL. STL downloads are available below.';
  }

  function draw() { renderer?.render(scene, camera); }
  function resize() {
    camera.aspect = sceneHost.clientWidth / Math.max(sceneHost.clientHeight, 1);
    camera.updateProjectionMatrix();
    renderer?.setSize(sceneHost.clientWidth, sceneHost.clientHeight);
    draw();
  }
  function frame() {
    if (!controls || content.children.length === 0) return;
    const bounds = new THREE.Box3().setFromObject(content);
    const sphere = bounds.getBoundingSphere(new THREE.Sphere());
    const fov = THREE.MathUtils.degToRad(camera.fov / 2);
    const distance = sphere.radius / Math.sin(Math.atan(Math.tan(fov) * Math.min(camera.aspect, 1))) * 1.12;
    controls.target.copy(sphere.center);
    camera.position.copy(sphere.center).add(
      new THREE.Vector3(1.0, 0.8, 1.3).normalize().multiplyScalar(distance)
    );
    controls.update();
    resize();
  }
  root.querySelector('[data-reset]')?.addEventListener('click', frame);
  const loader = new STLLoader();
  const geometryCache = new Map<string, Promise<THREE.BufferGeometry>>();
  function makeMesh(geometry: THREE.BufferGeometry, color: number) {
    return new THREE.Mesh(geometry, new THREE.MeshStandardMaterial({ color, roughness: 0.72 }));
  }
  function meshFor(model: Model) {
    const path = url(model);
    if (!geometryCache.has(path)) {
      geometryCache.set(path, loader.loadAsync(path).catch(error => {
        geometryCache.delete(path);
        throw error;
      }));
    }
    return geometryCache.get(path)!.then(geometry => {
      const mesh = makeMesh(geometry, model.color ?? graphite);
      if (model.position) mesh.position.set(...model.position);
      if (model.rotation) mesh.rotation.set(...model.rotation);
      return mesh;
    });
  }

  function listAssemblyParts(view: Assembly, single: boolean) {
    assemblyParts.hidden = single;
    if (single) return;
    const counts = new Map<string, { model: Part; quantity: number }>();
    for (const model of view.printParts ?? view.models) {
      const path = url(model);
      const entry = counts.get(path);
      if (entry) entry.quantity++;
      else counts.set(path, { model, quantity: 1 });
    }
    assemblyList.replaceChildren(...Array.from(counts.values(), ({ model, quantity }) => {
      const item = document.createElement('li');
      const link = document.createElement('a');
      link.href = url(model);
      link.download = `${model.name}.stl`;
      link.textContent = label(model.name);
      item.append(link);
      if (!view.printParts) item.append(` × ${quantity}`);
      return item;
    }));
  }

  let revision = 0;
  async function show(view: Assembly, single = false) {
    title.textContent = view.title;
    listAssemblyParts(view, single);
    if (!renderer) return;
    const current = ++revision;
    status.textContent = 'Loading model';
    try {
      const meshes = await Promise.all(view.models.map(meshFor));
      if (current !== revision) {
        meshes.forEach(mesh => mesh.material.dispose());
        return;
      }
      for (const child of [...content.children]) {
        content.remove(child);
        if (child instanceof THREE.Mesh) {
          child.material.dispose();
          if (child.userData.temporary) child.geometry.dispose();
        }
      }
      if (view.layout) layoutParts(meshes);
      content.add(...meshes);
      if (view.rails) {
        const length = view.title.startsWith('A06') ? 380 : 340;
        for (const x of [0, 70]) {
          const rail = makeMesh(new THREE.CylinderGeometry(10.5, 10.5, length, 48), plywood);
          rail.position.set(x, 0, 74.5);
          rail.userData.temporary = true;
          content.add(rail);
        }
      }
      if (view.shelf) {
        const shelf = makeMesh(new THREE.BoxGeometry(110, 145, 16), 0xc9ced8);
        shelf.position.set(55, 0, 8);
        shelf.userData.temporary = true;
        content.add(shelf);
      }
      if (view.printLayout) status.textContent = 'Print layout · Drag to orbit';
      else if (single || view.layout) status.textContent = 'Drag to orbit · Scroll to zoom';
      else status.textContent = 'Illustrative assembly · Drag to orbit';
      frame();
    } catch {
      if (current === revision) status.textContent = 'Model unavailable. Try reloading the page.';
    }
  }
  assemblySelect.addEventListener('change', () => {
    const assembly = views.get(assemblySelect.value);
    if (assembly) void show(assembly);
  });
  void show(assemblies.gridfinity);

  try {
    const response = await fetch(`${modelRoot}catalog.json`);
    if (!response.ok) throw new Error('Catalog unavailable');
    const groups: Record<string, CatalogGroup> = await response.json();
    for (const [folder, group] of Object.entries(groups)) {
      const name = familyLabel(folder);
      const models = group.parts.map(part => ({ folder, name: part }));
      addView('families', `family:${folder}`, { title: `${name} · all parts`, models, layout: true }, name);
      for (const plate of group.plates) {
        addView('plates', `plate:${folder}/${plate}`, {
          title: `${name} · ${label(plate)}`,
          models: [{ folder, name: plate }],
          printLayout: true,
        });
      }
      if (group.assembly) {
        // Early side-profile models use CAD Y as the vertical axis.
        const zUp = folder === hue || folder === grid || folder === a06 || folder === 'archive/laptop-v8';
        addView('cad-assemblies', `cad:${folder}`, {
          title: `${name} · CAD assembly`,
          models: [{ folder, name: group.assembly, rotation: [zUp ? 0 : quarter, 0, 0] }],
          printParts: models,
        }, name);
      }
    }
    function populate() {
      const query = filter.value.trim().toLowerCase();
      catalog.replaceChildren();
      for (const [folder, group] of Object.entries(groups)) {
        const groupLabel = familyLabel(folder);
        const visible = [...group.parts, ...group.plates].filter(name => `${groupLabel} ${label(name)} ${name}`.toLowerCase().includes(query));
        if (!visible.length) continue;
        const section = document.createElement('section');
        const heading = document.createElement('h3');
        heading.textContent = groupLabel;
        const list = document.createElement('ul');
        list.className = 'parts';
        for (const name of visible) {
          const item = document.createElement('li');
          const preview = document.createElement('button');
          preview.type = 'button';
          preview.textContent = label(name);
          preview.setAttribute('aria-label', `Preview ${label(name)}`);
          preview.addEventListener('click', () => {
            assemblySelect.selectedIndex = -1;
            void show({ title: label(name), models: [{ folder, name }] }, true);
            sceneHost.scrollIntoView({ block: 'center', behavior: 'instant' });
          });
          const download = document.createElement('a');
          download.href = url({ folder, name });
          download.download = `${name}.stl`;
          download.textContent = 'STL';
          download.setAttribute('aria-label', `Download ${label(name)} STL`);
          const add = document.createElement('button');
          add.type = 'button';
          add.textContent = 'Add to plate';
          add.setAttribute('aria-label', `Add ${label(name)} to build plate`);
          add.addEventListener('click', () => {
            const plate = readPlate();
            plate.push({ folder, name, x: -1, y: -1, angle: 0 });
            savePlate(plate);
            add.textContent = 'Added';
            setTimeout(() => { add.textContent = 'Add to plate'; }, 1500);
          });
          const actions = document.createElement('span');
          actions.className = 'part-actions';
          actions.append(download, add);
          item.append(preview, actions);
          list.append(item);
        }
        const familyButton = document.createElement('button');
        familyButton.type = 'button';
        familyButton.textContent = 'View all parts in 3D';
        familyButton.setAttribute('aria-label', `View all parts in 3D for ${groupLabel}`);
        familyButton.addEventListener('click', () => {
          const key = `family:${folder}`;
          assemblySelect.value = key;
          void show(views.get(key)!);
          sceneHost.scrollIntoView({ block: 'center', behavior: 'instant' });
        });
        section.append(heading, familyButton, list);
        catalog.append(section);
      }
      if (!catalog.childElementCount) catalog.textContent = 'No matching parts.';
    }
    filter.addEventListener('input', populate);
    populate();
  } catch {
    catalog.textContent = 'The catalog assets are missing. Run pnpm assets to generate the models.';
  }
}
