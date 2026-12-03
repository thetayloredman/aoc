let
  lib = import <nixpkgs/lib>;
  input = lib.removeSuffix "\n" (builtins.readFile ./input.txt);
  lines = lib.splitString "\n" input;
  grid = lib.map lib.stringToCharacters lines;
  w = lib.length (lib.head grid);
  h = lib.length grid;

  trees = lib.concatLists (
    lib.imap0 (
      y: row: lib.concatLists (lib.imap0 (x: cell: if cell == "#" then [ { inherit x y; } ] else [ ]) row)
    ) grid
  );
in
{
  part1 =
    let
      squares = lib.concatMap (
        a:
        let
          # all other points that are to the right and below a (dx>0 && dy>0)
          # and that form a square with a (dx==dy)
          candidates = lib.filter (
            b:
            let
              dx = b.x - a.x;
              dy = b.y - a.y;
            in
            dx > 0 && dy > 0 && dx == dy
          ) trees;
        in
        # for a=(ax, ay) and candidate b=(bx, by), the other two points of the square are
        # c=(bx, ay) and d=(ax, by)
        lib.filter (
          b:
          let
            c = {
              x = b.x;
              y = a.y;
            };
            d = {
              x = a.x;
              y = b.y;
            };
          in
          lib.elem c trees && lib.elem d trees
        ) candidates
      ) trees;
    in
    lib.length squares;

  part2 =
    let
      squares = lib.concatLists (lib.imap0 (
        i: a:
        builtins.trace "part2: ${toString (i + 1)}/${toString (lib.length trees)}" (
          let
            # all other points
            candidates = lib.filter (b: b.x != a.x || b.y != a.y) trees;
          in
          # for a=(ax, ay) and candidate b=(bx, by), we find the other two vertices c and d.
          lib.filter (
            b:
            let
              c = {
                x = (a.x + b.x) / 2.0 - (b.y - a.y) / 2.0;
                y = (a.y + b.y) / 2.0 + (b.x - a.x) / 2.0;
              };
              d = {
                x = (a.x + b.x) / 2.0 + (b.y - a.y) / 2.0;
                y = (a.y + b.y) / 2.0 - (b.x - a.x) / 2.0;
              };
            in
            lib.elem c trees && lib.elem d trees
          ) candidates
        )
      ) trees);
    in
    builtins.trace "part2: found ${toString (lib.length squares)} square candidates" (
      (lib.length squares) / 4
    );
}
