{ lib }:

let
  sublist = lib.lists.sublist;
  sublistFrom = start: list: sublist start (builtins.length list) list;

  parseStringBackslashRest =
    chars:
    let
      char = builtins.head chars;
    in
    if
      builtins.elem char [
        "\\"
        "'"
        "\""
      ]
    then
      {
        value = char;
        chars = (sublistFrom 1 chars);
      }
    else if char == "n" then
      {
        value = "\n";
        chars = (sublistFrom 1 chars);
      }
    else if char == "r" then
      {
        value = "\r";
        chars = (sublistFrom 1 chars);
      }
    else if char == "t" then
      {
        value = "\t";
        chars = (sublistFrom 1 chars);
      }
    else if char == "x" then
      # let
      #   ord = lib.trivial.fromHexString (sublist 1 2 chars);
      # { value = lib.trivial.fromHexString }
      throw "NOT IMPLEMENTED: '\xXX'" # TODO
    else if char == "u" then
      throw "NOT IMPLEMENTED: '\u{XXXX}'" # TODO
    else
      throw "Invalid escape sequence";

in
rec {
  parseStringRest =
    chars:
    let
      char = builtins.head chars;
    in
    if char == "\"" then
      {
        value = "";
        chars = sublistFrom 1 chars;
      }
    else if char == "\\" then
      let
        backslashRes = parseStringBackslashRest (sublistFrom 1 chars);
        result = parseStringRest backslashRes.chars;
      in
      {
        value = backslashRes.value + result.value;
        chars = result.chars;
      }
    else
      let
        result = parseStringRest (sublistFrom 1 chars);
      in
      {
        value = char + result.value;
        chars = result.chars;
      };

  parseCharRest =
    chars:
    let
      char = builtins.head chars;
    in
    if char == "'" then
      {
        value = "";
        chars = sublistFrom 1 chars;
      }
    else if char == "\\" then
      let
        result = parseStringBackslashRest (sublistFrom 1 chars);
      in
      if builtins.head result.chars != "'" then
        throw "Expected closing \"'\""
      else
        {
          value = result.value;
          chars = sublistFrom 1 result.chars;
        }
    else if builtins.elemAt chars 1 == "'" then
      {
        value = char;
        chars = sublistFrom 2 chars;
      }
    else
      throw "Expected closing \"'\"";

  parseMultilineStringRest = chars: throw "NOT IMPLEMENTED: multiline string";
}
