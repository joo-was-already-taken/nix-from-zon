{ lib }:

let
  sublist = lib.lists.sublist;
  findFirstIndex = lib.lists.findFirstIndex;
  fromChars = lib.strings.concatStrings;
  sublistFrom = start: list: sublist start (builtins.length list) list;
  foldl' = lib.lists.foldl';

  digitMap = {
    "0" = 0;
    "1" = 1;
    "2" = 2;
    "3" = 3;
    "4" = 4;
    "5" = 5;
    "6" = 6;
    "7" = 7;
    "8" = 8;
    "9" = 9;
    "a" = 10;
    "b" = 11;
    "c" = 12;
    "d" = 13;
    "e" = 14;
    "f" = 15;
    "A" = 10;
    "B" = 11;
    "C" = 12;
    "D" = 13;
    "E" = 14;
    "F" = 15;
  };
in
rec {
  parseBase =
    base: regex: chars:
    let
      isDigitOrUnderscore = c: c == "_" || builtins.match regex c != null;
      idx = findFirstIndex (c: !isDigitOrUnderscore c) (builtins.length chars) chars;
      endIdx = if idx == null then builtins.length chars else idx;
      digitChars = sublist 0 endIdx chars;
      filteredChars = builtins.filter (c: c != "_") digitChars;
      value = foldl' (acc: c: acc * base + digitMap.${c}) 0 filteredChars;
    in
    {
      inherit value;
      chars = sublistFrom endIdx chars;
    };

  parse =
    chars:
    let
      firstTwo = fromChars (sublist 0 2 chars);
    in
    if firstTwo == "0b" || firstTwo == "0B" then
      parseBase 2 "[01]" (sublistFrom 2 chars)
    else if firstTwo == "0o" || firstTwo == "0O" then
      parseBase 8 "[0-7]" (sublistFrom 2 chars)
    else if firstTwo == "0x" || firstTwo == "0X" then
      parseBase 16 "[0-9a-fA-F]" (sublistFrom 2 chars)
    else
      parseBase 10 "[0-9]" chars;
}
