const { grid, size } = require("./lib.js");

// all possible rotations and flips of this array are
const transformations = [
  // Identity
  (g) => g,
  // Flip horizontally
  (g) => g.map((row) => [...row].reverse()),
  // Flip vertically
  (g) => [...g].reverse(),
  // Rotate 180 degs
  (g) => [...g].reverse().map((row) => [...row].reverse()),
  // Rotate 90 degs clockwise
  (g) => g[0].map((_, i) => g.map((row) => row[i]).reverse()),
  // Rotate 90 degs counter-clockwise
  (g) => g[0].map((_, i) => g.map((row) => row[row.length - 1 - i])),
  // Diagonal flip (top-left to bottom-right)
  (g) => g[0].map((_, i) => g.map((row) => row[i])),
  // Diagonal flip (top-right to bottom-left)
  (g) => g[0].map((_, i) => g.map((row) => row[row.length - 1 - i])).reverse(),
];

const position = (g, x) => {
  for (let i = 0; i < size; i++)
    for (let j = 0; j < size; j++) if (g[i][j] === x) return [i, j];
};

const targets = {
  1: [47, 30],
  2: [29, 59],
  3: [56, 35],
};

const findSatisfyingTransformation = () => {
  for (const t of transformations) {
    const g = t(grid);

    const p1 = position(g, "1");
    const p2 = position(g, "2");
    const p3 = position(g, "3");

    const matches = [p2, p3].every((p, i) => {
      const id = i + 2;

      return (
        p[0] - p1[0] === targets[id][0] - targets[1][0] &&
        p[1] - p1[1] === targets[id][1] - targets[1][1]
      );
    });

    if (matches)
      return {
        grid: g,
        offset: [targets[1][0] - p1[0], targets[1][1] - p1[1]],
      };
  }

  return null;
};

const transformedGrid = findSatisfyingTransformation();

const [gx, gy] = position(transformedGrid.grid, "2026");
const [ox, oy] = transformedGrid.offset;

console.log(`${gx + ox},${gy + oy}`);
