let
  lib = import <nixpkgs/lib>;
  input = builtins.readFile ./input.txt;
  chars = lib.stringToCharacters input;
  waypoints = [
    "r"
    "o"
    "y"
    "g"
    "b"
    "v"
  ];
  size = 10000;
  world = builtins.concatLists (builtins.genList (_: waypoints) size);
in
rec {
  totalDistance =
    chars:
    let
      step =
        steps: pos:
        if steps == [ ] then
          pos
        else
          let
            head = builtins.head steps;
            tail = builtins.tail steps;
            future = lib.lists.drop (pos + 1) world;
            ahead = lib.lists.findFirstIndex (x: x == head) null future;
            pos' = pos + ahead + 1;
          in
          step tail pos';
    in
    step chars 0;
  part1 = totalDistance chars;

  part2 =
    let
      orderForFurthest =
        firstChar:
        let
          rol =
            n: xs:
            let
              len = builtins.length xs;
            in
            lib.lists.take (len - n) (lib.lists.drop n xs);
          firstIdx = lib.lists.findFirstIndex (x: x == firstChar) null chars;
          wp' = rol firstIdx waypoints;
        in
        [ (builtins.head wp') ] ++ lib.reverseList (lib.lists.drop 1 wp');

      order = orderForFurthest (builtins.head chars);
      ranks = builtins.listToAttrs (lib.imap0 (value: name: { inherit name value; }) order);

      furthestProgram = lib.sort (a: b: ranks.${a} < ranks.${b}) chars;
    in
    totalDistance furthestProgram;
}
