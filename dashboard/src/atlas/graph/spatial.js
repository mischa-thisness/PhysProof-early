// Static world-space buckets for the two fixed layouts. The animated morph
// falls back to a full scan: endpoint boxes cannot bound every interpolant.
export function createSpatialIndex(positions, count, cellSize = 128) {
  const grids = [new Map(), new Map()];
  for (let i = 0; i < count; i++) {
    for (let layout = 0; layout < 2; layout++) {
      const p = 4 * i + 2 * layout;
      const x = Math.floor(positions[p] / cellSize), y = Math.floor(positions[p + 1] / cellSize);
      const key = x + ',' + y;
      let cell = grids[layout].get(key);
      if (!cell) { cell = []; grids[layout].set(key, cell); }
      cell.push(i);
    }
  }
  const all = Array.from({ length: count }, (_, i) => i);
  return {
    query(t, minX, minY, maxX, maxY) {
      if (t !== 0 && t !== 1) return all;
      const x0 = Math.floor(minX / cellSize), y0 = Math.floor(minY / cellSize);
      const x1 = Math.floor(maxX / cellSize), y1 = Math.floor(maxY / cellSize);
      const grid = grids[t];
      if ((x1 - x0 + 1) * (y1 - y0 + 1) > grid.size * 2) return all;
      const found = [];
      for (let x = x0; x <= x1; x++) for (let y = y0; y <= y1; y++) {
        const cell = grid.get(x + ',' + y);
        if (cell) for (const i of cell) found.push(i);
      }
      return found;
    },
  };
}
