# hey, I said I'd solve it in nix, I never said it would be PURE nix

let
  pkgs = import <nixpkgs> { };
  inherit (pkgs) lib;

  solved =
    pkgs.runCommand "solved"
      {
        buildInputs = [ pkgs.nodejs ];
        src = ./.;
      }
      ''
        ln -s ${./input.txt} input.txt
        mkdir $out
        node $src/part1.js > $out/part1
        node $src/part2.js > $out/part2
      '';
in
{
  part1 = builtins.fromJSON (builtins.readFile "${solved}/part1");
  part2 = lib.removeSuffix "\n" (builtins.readFile "${solved}/part2");
}
