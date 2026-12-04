let
  lib = import <nixpkgs/lib>;
  input = lib.removeSuffix "\n" (builtins.readFile ./input.txt);
  lines = map lib.stringToCharacters (lib.strings.splitString "\n" input);
  mod = a: b: a - (b * (a / b));
  updateAt =
    list: index: newVal:
    builtins.genList (i: if i == index then newVal else builtins.elemAt list i) (builtins.length list);
in
rec {
  genPart1 =
    lines:
    let
      sum = builtins.foldl' (acc: x: acc + x) 0;
    in
    sum (
      map (
        line:
        let
          lineLength = builtins.length line;
        in
        # algorithm: try all instruction lengths from 0...len(line). for every non-? character in
        # the input, check what's contained in that cell of the instructions. if it's unset, set it
        # to the current character. if it's set, and doesn't match the current character, fail.
        let
          tries = builtins.genList (
            n:
            let
              instrLength = n + 1;
            in
            let
              emptyInstructions = builtins.genList (i: " ") instrLength;
              result = lib.debug.trace "Trying period ${toString instrLength}" builtins.foldl' (
                ia: pos:
                let
                  instructions =
                    if pos != 0 && mod pos 5000 == 0 then
                      builtins.trace "Period ${toString instrLength}: position ${toString pos}/${toString lineLength}" ia
                    else
                      ia;
                in
                if instructions == null then
                  null
                else
                  let
                    char = builtins.elemAt line pos;
                    index = mod pos instrLength;
                    instrChar = builtins.elemAt instructions index;
                  in
                  if char == "?" then
                    instructions
                  else if instrChar == " " then
                    updateAt instructions index char
                  else if instrChar == char then
                    instructions
                  else
                    null
              ) emptyInstructions (builtins.genList (pos: pos) lineLength);
            in
            if result == null then null else instrLength
          ) (builtins.length line);
          filtered = lib.filter (x: x != null) tries;
          lowest = builtins.head (lib.sort (a: b: a < b) filtered);
        in
        lib.debug.traceSeq line lib.debug.traceSeq tries lib.debug.traceSeq lowest lowest
      ) lines
    );
  part1 = genPart1 lines;

  part2 =
    # merge all lines together into one long string, then run the same algorithm as part1
    let
      merged = lib.stringToCharacters (lib.concatStrings (map (line: lib.concatStrings line) lines));
    in
    genPart1 [ merged ];
}
