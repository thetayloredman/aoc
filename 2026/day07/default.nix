let
  lib = import <nixpkgs/lib>;
  input = lib.removeSuffix "\n" (builtins.readFile ./input.txt);

  parse =
    line:
    let
      parts = lib.splitString " " line;
      location = builtins.elemAt parts 0;
      toPair =
        str:
        let
          pair = lib.splitString "," str;
        in
        {
          x = lib.toInt (lib.removePrefix "+" (builtins.elemAt pair 0));
          y = lib.toInt (lib.removePrefix "+" (builtins.elemAt pair 1));
        };
    in
    if builtins.elemAt parts 2 == "at" then
      {
        name = location;
        value.at = toPair (builtins.elemAt parts 3);
      }
    else if builtins.elemAt parts 3 == "from" then
      {
        name = location;
        value.base = builtins.elemAt parts 4;
        value.offset = toPair (builtins.elemAt parts 2);
      }
    else if builtins.elemAt parts 2 == "between" then
      {
        name = location;
        value.from = builtins.elemAt parts 3;
        value.to = builtins.elemAt parts 5;
      }
    else
      throw "Unknown line format: ${line}";

  locs = builtins.listToAttrs (map parse (lib.splitString "\n" input));

  loc =
    name:
    let
      instr = locs.${name};
    in
    if instr ? at then instr.at
    else if instr ? base then
      let
        baseLoc = loc instr.base;
      in
      {
        x = baseLoc.x + instr.offset.x;
        y = baseLoc.y + instr.offset.y;
      }
    else if instr ? from && instr ? to then
      let
        fromLoc = loc instr.from;
        toLoc = loc instr.to;
      in
      {
        x = (fromLoc.x + toLoc.x) / 2;
        y = (fromLoc.y + toLoc.y) / 2;
      }
    else
      throw "Failed to find ${name}";

in
{
  part1 = loc "SHOVEL";
  # dnf
  part2 = loc "X";
}
