let
  lib = import <nixpkgs/lib>;

  seed = "bckpswvt";
  start = 1227;
  len = 16;

  reverse = str: lib.concatStrings (lib.reverseList (lib.stringToCharacters str));

  extend =
    str: n:
    let
      piece = builtins.substring (n - 1) n str;
    in
    str + reverse piece;

  _extendToLength =
    str: len: step:
    (
      if builtins.stringLength str >= len then str else _extendToLength (extend str step) len (step + 1)
    );

  extendToLength = str: len: _extendToLength str len 1;

in
{
  part1 =
    let
      needed = start + len;
      extended = extendToLength seed needed;
    in
    builtins.substring (start - 1) len extended;

  # dnf
  part2 =
    let
      start' = start + 100000000000000;
      needed = start' + len;
      extended = extendToLength seed needed;
    in
    builtins.substring (start' - 1) len extended;
}
