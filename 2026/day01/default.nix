let
  lib = import <nixpkgs/lib>;
  rawInput = builtins.readFile ./input.txt;
  nums = lib.splitString "\n" (lib.strings.removeSuffix "\n" rawInput);

  groups = builtins.groupBy lib.id nums;
  counts = lib.mapAttrsToList (k: v: {
    k = lib.toInt k;
    c = builtins.length v;
  }) groups;

  sorted = sortFn: lib.sort (a: b: sortFn a.c b.c) counts;
  top3 = sortFn: lib.take 3 (sorted sortFn);
  xs = sortFn: map (x: x.k) (top3 sortFn);
  total = sortFn: lib.foldl' (a: b: a * b) 1 (xs sortFn);
in
{
  part1 = total (a: b: a > b);

  part2 = total (a: b: a < b);
}
