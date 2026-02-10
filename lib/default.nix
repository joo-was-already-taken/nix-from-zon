{ lib }:

let
  parsers = import ./parsers.nix { inherit lib; };
in
{
  fromZON =
    str:
    let
      result = parsers.parseExpression (lib.strings.stringToCharacters str);
    in
    if parsers.skipWhitespace result.chars != [ ] then
      throw "File contains more than one expression"
    else
      result.value;
}
