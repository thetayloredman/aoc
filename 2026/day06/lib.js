const fs = require("node:fs");
const input = fs
  .readFileSync("./input.txt", "utf-8")
  .trim()
  .split("\n")
  .map((line) => line.split("-"))
  .map(([a, bs]) => [a, bs.split(",")]);

// scan through the list once, populating the undirected graph
const graph = new Map();
for (const [a, bs] of input) {
  if (!graph.has(a)) graph.set(a, []);
  for (const b of bs) {
    graph.get(a).push(b);
    if (!graph.has(b)) graph.set(b, []);
    graph.get(b).push(a);
  }
}

// solution algorithm:
// 1. one of the vertices has two edges. this is a corner.
// 2. then, we know its two neighbors, and can insert them.
// 3. then, we can "complete the square" because we know which element connects to the two neighbors.
// 4. then, repeat one step down the line until we have a complete graph.

const size = Math.sqrt(graph.size);
const grid = Array.from({ length: size }, () => Array(size).fill(null));

// bootstrap by picking a corner
const corner = [...graph.entries()].find(
  ([_, neighbors]) => neighbors.length === 2,
);
const [cornerId, cornerNeighbors] = corner;
grid[0][0] = cornerId;
// gotta give a concrete angle to the grid
grid[0][1] = cornerNeighbors[0];
grid[1][0] = cornerNeighbors[1];

// solving order:
// x 1 3 6
// 1 2 4 7
// 3 4 5 8
// 6 7 8 9
// ------>y
// so: 1,0 -> 0,1 -> 1,1 -> 2,0 -> 0,2 -> 1,2 -> 2,1 -> 2,2 ...
const order = [[0, 0]];
for (let layer = 1; layer < size; layer++) {
  order.push([layer, 0], [0, layer]);
  for (let offset = 1; offset < layer; offset++) {
    order.push([offset, layer], [layer, offset]);
  }
  order.push([layer, layer]);
}
order.shift();
order.shift();
order.shift(); // we've already added the first 3

function solveSquare(x, y) {
  // figure out which value must be in this square based on what's already in the grid
  const neighbors = [];
  if (x > 0) neighbors.push(grid[x - 1][y]);
  if (y > 0) neighbors.push(grid[x][y - 1]);
  if (x < size - 1 && grid[x + 1][y]) neighbors.push(grid[x + 1][y]);
  if (y < size - 1 && grid[x][y + 1]) neighbors.push(grid[x][y + 1]);

  // find the value that connects to all of the neighbors
  const candidates = graph
    .get(neighbors[0])
    .filter(
      (n) =>
        neighbors
          .slice(1)
          .every((neighbor) => graph.get(n).includes(neighbor)) &&
        !grid.flat().includes(n),
    );

  if (candidates.length !== 1) {
    throw new Error(
      `Expected exactly one candidate for square (${x}, ${y}), but found ${candidates.length}: ${candidates}`,
    );
  }

  grid[x][y] = candidates[0];
}

for (const [x, y] of order) {
  // console.log(grid.map((row) => row.join(" ")).join("\n"));
  solveSquare(x, y);
}

// console.log(grid.map((row) => row.join(" ")).join("\n"));

module.exports = { graph, grid, size };
