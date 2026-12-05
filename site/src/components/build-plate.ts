import { Group, Mesh, MeshBasicMaterial, Vector3, type BufferGeometry } from 'three';
import { STLLoader } from 'three/addons/loaders/STLLoader.js';
import { STLExporter } from 'three/addons/exporters/STLExporter.js';
import { partName, readPlate, savePlate, type CatalogPart, type PlateItem } from './plate-selection';

type Point = [number, number];
type Entry = PlateItem & { geometry: BufferGeometry; outline: Point[] };
type Rect = { x: number; y: number; w: number; h: number };
type Catalog = Record<string, { parts: string[]; plates: string[] }>;
const gap = 4;
const margin = 3;
const slicerOrigin = 'https://grid.space';
const palette = ['#91c7ca', '#e8a280', '#c2ace2', '#a9bd83', '#e4c173'];

function outlineOf(geometry: BufferGeometry) {
  const points = new Map<string, Point>();
  const vertices = geometry.getAttribute('position');
  for (let i = 0; i < vertices.count; i++) {
    const x = vertices.getX(i);
    const y = vertices.getY(i);
    points.set(`${x},${y}`, [x, y]);
  }
  const sorted = [...points.values()].sort((a, b) => a[0] - b[0] || a[1] - b[1]);
  const turn = (a: Point, b: Point, c: Point) =>
    (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
  function half(sequence: Point[]) {
    const edge: Point[] = [];
    for (const point of sequence) {
      while (edge.length > 1 && turn(edge[edge.length - 2], edge[edge.length - 1], point) <= 0) edge.pop();
      edge.push(point);
    }
    return edge.slice(0, -1);
  }
  return [...half(sorted), ...half(sorted.reverse())];
}

function rotate(point: Point, angle: number): Point {
  const [x, y] = point;
  switch (angle) {
    case 90: return [-y, x];
    case 180: return [-x, -y];
    case 270: return [y, -x];
    default: return point;
  }
}
function footprint(entry: Entry, angle = entry.angle) {
  const points = entry.outline.map(point => rotate(point, angle));
  const minX = Math.min(...points.map(point => point[0]));
  const minY = Math.min(...points.map(point => point[1]));
  return {
    minX, minY, points,
    w: Math.max(...points.map(point => point[0])) - minX,
    h: Math.max(...points.map(point => point[1])) - minY,
  };
}
function rectangle(entry: Entry): Rect {
  const { w, h } = footprint(entry);
  return { x: entry.x, y: entry.y, w, h };
}
function intersects(a: Rect, b: Rect, space = 0) {
  const tolerance = .001;
  return a.x < b.x + b.w + space - tolerance && a.x + a.w + space - tolerance > b.x &&
    a.y < b.y + b.h + space - tolerance && a.y + a.h + space - tolerance > b.y;
}
function inside(r: Rect, width: number, depth: number) {
  return r.x >= 0 && r.y >= 0 && r.x + r.w <= width + .001 && r.y + r.h <= depth + .001;
}
function place(entry: Entry, existing: Rect[], width: number, depth: number) {
  const xs = [margin, ...existing.map(r => r.x + r.w + gap)].sort((a, b) => a - b);
  const ys = [margin, ...existing.map(r => r.y + r.h + gap)].sort((a, b) => a - b);
  for (const y of ys) for (const x of xs) for (const angle of [entry.angle, (entry.angle + 90) % 360]) {
    const { w, h } = footprint(entry, angle);
    const trial = { x, y, w, h };
    if (inside(trial, width - margin, depth - margin) && !existing.some(r => intersects(trial, r, gap))) {
      Object.assign(entry, { x, y, angle });
      return true;
    }
  }
  Object.assign(entry, { x: width + gap, y: margin });
  return false;
}

export async function setupPlate(root: HTMLElement) {
  const query = <T extends HTMLElement>(selector: string) => root.querySelector<T>(selector)!;
  const canvas = query<HTMLCanvasElement>('[data-bed]');
  const context = canvas.getContext('2d');
  if (!context) return;
  const status = query('[data-plate-status]');
  const widthInput = query<HTMLInputElement>('[data-bed-width]');
  const depthInput = query<HTMLInputElement>('[data-bed-depth]');
  const select = query<HTMLSelectElement>('[data-plate-catalog]');
  const list = query('[data-plate-items]');
  const download = query<HTMLButtonElement>('[data-export]');
  const slice = query<HTMLButtonElement>('[data-slice]');
  const slicer = query<HTMLIFrameElement>('[data-slicer]');
  const slicerStatus = query('[data-slicer-status]');
  const modelRoot = root.dataset.modelRoot!;
  const cache = new Map<string, Promise<{ geometry: BufferGeometry; outline: Point[] }>>();
  const catalog = new Map<string, CatalogPart>();
  const entries: Entry[] = [];
  let selected: Entry | undefined;
  let busy = false;
  let restoring = true;
  let lockedMessage = '';
  let drag: { entry: Entry; dx: number; dy: number } | undefined;

  try {
    const bed = JSON.parse(sessionStorage.getItem('deskshelf-bed') ?? 'null');
    if (bed) [widthInput.value, depthInput.value] = [bed.width, bed.depth];
  } catch { /* Use the default bed size. */ }
  const size = () => ({
    width: Math.max(30, Math.min(1000, Number(widthInput.value) || 220)),
    depth: Math.max(30, Math.min(1000, Number(depthInput.value) || 220)),
  });
  function view() {
    const { width, depth } = size();
    const scale = Math.min((canvas.width - 64) / width, (canvas.height - 64) / depth);
    return { width, depth, scale, left: (canvas.width - width * scale) / 2, top: (canvas.height - depth * scale) / 2 };
  }

  function draw() {
    const { width, depth, scale, left, top } = view();
    const rectangles = entries.map(rectangle);
    const outside = rectangles.some(r => !inside(r, width, depth));
    const crowded = rectangles.some((r, i) => rectangles.slice(i + 1).some(other => intersects(r, other, gap)));
    context!.clearRect(0, 0, canvas.width, canvas.height);
    context!.fillStyle = '#172533';
    context!.fillRect(0, 0, canvas.width, canvas.height);
    context!.save();
    context!.translate(left, top);
    context!.scale(scale, scale);
    context!.fillStyle = '#24394a';
    context!.fillRect(0, 0, width, depth);
    context!.strokeStyle = '#40596c';
    context!.lineWidth = 1 / scale;
    const line = width > 400 || depth > 400 ? 25 : 10;
    for (let x = line; x < width; x += line) {
      context!.beginPath(); context!.moveTo(x, 0); context!.lineTo(x, depth); context!.stroke();
    }
    for (let y = line; y < depth; y += line) {
      context!.beginPath(); context!.moveTo(0, y); context!.lineTo(width, y); context!.stroke();
    }
    context!.strokeStyle = '#9db4c2';
    context!.strokeRect(0, 0, width, depth);
    entries.forEach((entry, i) => {
      const { minX, minY, points } = footprint(entry);
      const conflict = !inside(rectangles[i], width, depth) ||
        rectangles.some((other, j) => i !== j && intersects(rectangles[i], other, gap));
      context!.beginPath();
      points.forEach(([x, y], j) => {
        const xx = x - minX + entry.x;
        const yy = depth - (y - minY + entry.y);
        if (j === 0) context!.moveTo(xx, yy);
        else context!.lineTo(xx, yy);
      });
      context!.closePath();
      context!.fillStyle = conflict ? '#ed8b8f' : palette[i % palette.length];
      context!.fill();
      context!.strokeStyle = entry === selected ? '#fff' : '#172533';
      context!.lineWidth = (entry === selected ? 3 : 1) / scale;
      context!.stroke();
      const r = rectangles[i];
      context!.fillStyle = '#172533';
      context!.font = `bold ${17 / scale}px system-ui`;
      context!.textAlign = 'center';
      context!.textBaseline = 'middle';
      context!.fillText(String(i + 1), r.x + r.w / 2, depth - r.y - r.h / 2);
    });
    context!.restore();
    const warning = outside ? 'Some parts are outside the plate.' : crowded ? 'Leave at least 4 mm between part footprints.' : '';
    status.textContent = lockedMessage || (busy ? 'Loading STL' : warning ||
      (entries.length ? `${entries.length} ${entries.length === 1 ? 'part' : 'parts'} ready, with 4 mm spacing.` : 'Add a part to begin.'));
    download.disabled = slice.disabled = !entries.length || outside || crowded || busy;
  }
  function persist() {
    savePlate(entries.map(({ folder, name, x, y, angle }) => ({ folder, name, x, y, angle })));
    sessionStorage.setItem('deskshelf-bed', JSON.stringify(size()));
  }
  function update() { if (!restoring) persist(); renderItems(); draw(); }

  function renderItems() {
    list.replaceChildren(...entries.map((entry, index) => {
      const item = document.createElement('div');
      item.className = 'plate-item';
      const title = document.createElement('strong');
      title.textContent = `${index + 1}. ${partName(entry.name)}`;
      const controls = document.createElement('div');
      controls.className = 'plate-item-controls';
      for (const axis of ['x', 'y'] as const) {
        const label = document.createElement('label');
        label.append(axis.toUpperCase());
        const input = document.createElement('input');
        input.type = 'number';
        input.step = '0.5';
        input.valueAsNumber = entry[axis];
        input.setAttribute('aria-label', `${title.textContent} ${axis.toUpperCase()} position in mm`);
        input.addEventListener('change', () => {
          if (Number.isFinite(input.valueAsNumber)) entry[axis] = input.valueAsNumber;
          selected = entry;
          update();
        });
        label.append(input);
        controls.append(label);
      }
      const button = (text: string, action: () => void) => {
        const node = document.createElement('button');
        node.type = 'button';
        node.textContent = text;
        node.addEventListener('click', action);
        return node;
      };
      controls.append(
        button('Rotate 90°', () => { entry.angle = (entry.angle + 90) % 360; selected = entry; update(); }),
        button('Duplicate', () => { void add(entry); }),
        button('Remove', () => { entries.splice(index, 1); if (selected === entry) selected = undefined; update(); }),
      );
      item.append(title, controls);
      return item;
    }));
  }

  async function mesh(part: CatalogPart) {
    const key = `${part.folder}/${part.name}`;
    let pending = cache.get(key);
    if (!pending) {
      pending = new STLLoader().loadAsync(`${modelRoot}${key}.stl`).then(geometry => {
        geometry.computeBoundingBox();
        return { geometry, outline: outlineOf(geometry) };
      }).catch(error => { cache.delete(key); throw error; });
      cache.set(key, pending);
    }
    return pending;
  }

  async function add(part: CatalogPart, saved?: PlateItem) {
    if (busy) return;
    busy = true;
    lockedMessage = '';
    draw();
    try {
      const shape = await mesh(part);
      const entry = { ...part, x: -1, y: -1, angle: 0, ...saved, ...shape };
      const { width, depth } = size();
      if (!saved || (entry.x === -1 && entry.y === -1)) {
        place(entry, entries.map(rectangle).filter(r => inside(r, width, depth)), width, depth);
      }
      entries.push(entry);
      selected = entry;
    } catch {
      lockedMessage = `Could not load ${partName(part.name)}.`;
    } finally {
      busy = false;
      update();
    }
  }

  query('[data-add-form]').addEventListener('submit', event => {
    event.preventDefault();
    const part = catalog.get(select.value);
    if (part) void add(part);
  });
  query('[data-pack]').addEventListener('click', () => {
    lockedMessage = '';
    const { width, depth } = size();
    const sorted = [...entries].sort((a, b) => {
      const aa = footprint(a), bb = footprint(b);
      return bb.w * bb.h - aa.w * aa.h;
    });
    const placed: Rect[] = [];
    for (const entry of sorted) {
      if (place(entry, placed, width, depth)) placed.push(rectangle(entry));
    }
    update();
  });
  for (const input of [widthInput, depthInput]) input.addEventListener('change', () => {
    const { width, depth } = size();
    [widthInput.value, depthInput.value] = [String(width), String(depth)];
    update();
  });

  function pointer(event: PointerEvent): Point {
    const bounds = canvas.getBoundingClientRect();
    const { left, top, scale, depth } = view();
    return [(event.offsetX * canvas.width / bounds.width - left) / scale,
      depth - (event.offsetY * canvas.height / bounds.height - top) / scale];
  }
  canvas.addEventListener('pointerdown', event => {
    const [x, y] = pointer(event);
    const entry = [...entries].reverse().find(item => {
      const r = rectangle(item);
      return x >= r.x && x <= r.x + r.w && y >= r.y && y <= r.y + r.h;
    });
    if (!entry) return;
    selected = entry;
    drag = { entry, dx: x - entry.x, dy: y - entry.y };
    canvas.setPointerCapture(event.pointerId);
    draw();
  });
  canvas.addEventListener('pointermove', event => {
    if (!drag) return;
    const [x, y] = pointer(event);
    drag.entry.x = Math.round((x - drag.dx) * 2) / 2;
    drag.entry.y = Math.round((y - drag.dy) * 2) / 2;
    draw();
  });
  for (const name of ['pointerup', 'pointercancel']) canvas.addEventListener(name, () => {
    if (!drag) return;
    drag = undefined;
    update();
  });

  function plateSTL() {
    const group = new Group();
    const material = new MeshBasicMaterial();
    for (const entry of entries) {
      const { minX, minY } = footprint(entry);
      const mesh = new Mesh(entry.geometry, material);
      mesh.rotateZ(entry.angle * Math.PI / 180);
      mesh.position.copy(new Vector3(entry.x - minX, entry.y - minY, -entry.geometry.boundingBox!.min.z));
      group.add(mesh);
    }
    group.updateMatrixWorld(true);
    const result = new STLExporter().parse(group, { binary: true });
    material.dispose();
    return result.buffer as ArrayBuffer;
  }
  download.addEventListener('click', () => {
    const address = URL.createObjectURL(new Blob([plateSTL()], { type: 'model/stl' }));
    const link = document.createElement('a');
    link.href = address;
    link.download = 'deskshelf-build-plate.stl';
    link.click();
    setTimeout(() => URL.revokeObjectURL(address), 1000);
  });

  let pending: { url: string; replace: boolean } | undefined;
  let slicerReady = false;
  let imported = false;
  let handshake: number | undefined;
  let slicerTimeout: number | undefined;
  function sendToSlicer() {
    if (!pending || !slicer.contentWindow) return;
    if (pending.replace) slicer.contentWindow.postMessage({ clear: true }, slicerOrigin);
    slicer.contentWindow.postMessage({ load: pending.url }, slicerOrigin);
    pending = undefined;
    slicerStatus.textContent = 'Sending the arranged plate to Kiri:Moto';
  }
  function connectSlicer() {
    slicer.contentWindow?.postMessage({ connect: window.location.origin }, slicerOrigin);
  }
  slicer.addEventListener('load', connectSlicer);
  window.addEventListener('message', event => {
    if (event.origin !== slicerOrigin || event.source !== slicer.contentWindow) return;
    if (event.data?.event === 'connected') {
      slicerReady = true;
      window.clearInterval(handshake);
      sendToSlicer();
    }
    if (event.data?.event === 'loaded') {
      imported = true;
      window.clearTimeout(slicerTimeout);
      slicerStatus.textContent = 'Plate loaded. Select your printer and filament before slicing.';
    }
  });
  slice.addEventListener('click', () => {
    const section = query('[data-slicer-section]');
    if (imported && !window.confirm('Replace the current slicer workspace with this plate?')) return;
    section.hidden = false;
    slicerStatus.textContent = 'Loading Kiri:Moto';
    const reader = new FileReader();
    reader.addEventListener('load', () => {
      // A data URL transports the local STL without a file upload or a server.
      // The suffix lets Kiri:Moto's URL loader select its STL parser.
      pending = { url: `${reader.result}#deskshelf-build-plate.stl`, replace: imported };
      if (slicerReady) sendToSlicer();
    });
    reader.readAsDataURL(new Blob([plateSTL()], { type: 'model/stl' }));
    if (!slicer.getAttribute('src')) slicer.src = `${slicerOrigin}/kiri/`;
    if (!slicerReady) {
      window.clearInterval(handshake);
      handshake = window.setInterval(connectSlicer, 400);
    }
    window.clearTimeout(slicerTimeout);
    slicerTimeout = window.setTimeout(() => {
      window.clearInterval(handshake);
      slicerStatus.textContent = 'The slicer has not confirmed the import. You can download the STL and open Kiri:Moto in a new tab.';
    }, 25000);
    section.scrollIntoView({ block: 'start' });
  });

  try {
    const response = await fetch(`${modelRoot}catalog.json`);
    if (!response.ok) throw new Error('Catalog unavailable');
    const groups: Catalog = await response.json();
    for (const [folder, group] of Object.entries(groups)) {
      const section = document.createElement('optgroup');
      section.label = folder.split('/').at(-1)!.replace(/-/g, ' ');
      if (folder.startsWith('archive/')) section.label += ' (archive)';
      for (const name of [...group.parts, ...group.plates]) {
        const value = `${folder}/${name}`;
        catalog.set(value, { folder, name });
        section.append(new Option(partName(name), value));
      }
      select.append(section);
    }
    select.disabled = true;
    for (const saved of readPlate()) {
      const part = catalog.get(`${saved.folder}/${saved.name}`);
      if (part) await add(part, saved);
    }
    select.disabled = false;
    restoring = false;
    update();
  } catch {
    status.textContent = 'The parts catalog could not be loaded.';
  }
}
