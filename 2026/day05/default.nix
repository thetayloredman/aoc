let
  lib = import <nixpkgs/lib>;
  input = lib.removeSuffix "\n" (builtins.readFile ./input.txt);
  steps = map (x: lib.removeSuffix "]" (lib.removePrefix "[" x)) (lib.splitString " " input);

  sum = builtins.foldl' (a: b: a + b) 0;

  toOctalString =
    n:
    let
      baseDigits = lib.toBaseDigits 8 n;
    in
    if builtins.length baseDigits == 0 then "0" else lib.concatStrings (map (x: toString x) baseDigits);

  apply =
    x: step:
    let
      xStr = toString x;
    in
    if step == "bksp" then
      if builtins.stringLength xStr > 1 then
        lib.toInt (builtins.substring 0 (builtins.stringLength xStr - 1) xStr)
      else
        0
    else if step == "oct" then
      lib.toInt (toOctalString x)
    else if lib.hasInfix "->" step then
      let
        parts = lib.splitString "->" step;
        from = builtins.elemAt parts 0;
        to = builtins.elemAt parts 1;
        stripLeadingZeros =
          s:
          if builtins.stringLength s > 1 && builtins.substring 0 1 s == "0" then
            stripLeadingZeros (builtins.substring 1 (builtins.stringLength s - 1) s)
          else
            s;
      in
      lib.toInt (stripLeadingZeros (lib.replaceString from to xStr))
    else if builtins.substring 0 1 step == "/" then
      x / lib.toInt (builtins.substring 1 (builtins.stringLength step - 1) step)
    else if builtins.substring 0 1 step == "*" then
      x * lib.toInt (builtins.substring 1 (builtins.stringLength step - 1) step)
    else if x == 0 then
      lib.toInt step
    else
      lib.toInt (xStr + step);
in
{
  part1 =
    let
      permutationsOfLength =
        k: list:
        if k == 0 then
          [ [ ] ]
        else
          builtins.concatMap (e: map (p: [ e ] ++ p) (permutationsOfLength (k - 1) list)) list;
      perms = permutationsOfLength 3 steps;
      calc = steps: builtins.foldl' apply 0 steps;
    in
    sum (lib.unique (map calc perms));

  part2 =
    let
      apply' =
        x: step:
        let
          x' = apply x step;
        in
        if builtins.stringLength (toString x') > 4 then x else x';

      reachable = builtins.genericClosure {
        startSet = [
          {
            key = "0";
            val = 0;
          }
        ];
        operator =
          item:
          map (
            step:
            let
              x' = apply' item.val step;
            in
            {
              key = toString x';
              val = x';
            }
          ) steps;
      };
    in
    sum (lib.unique (map (item: item.val) reachable));
}
