export type CatalogPart = { folder: string; name: string };
export type PlateItem = CatalogPart & { x: number; y: number; angle: number };

export const partName = (name: string) =>
  name.replace(/_/g, ' ').replace(/^./, letter => letter.toUpperCase());

export function readPlate(): PlateItem[] {
  try {
    const data = JSON.parse(sessionStorage.getItem('deskshelf-plate') ?? '[]');
    return Array.isArray(data) ? data : [];
  } catch {
    return [];
  }
}

export function savePlate(items: PlateItem[]) {
  sessionStorage.setItem('deskshelf-plate', JSON.stringify(items));
}
