{ lib, parsers }:

let
  toChars = lib.strings.stringToCharacters;
in
with parsers;
{
  "parseExpression integer single digit" =
    parseExpression (toChars "1") == {
      value = 1;
      chars = [ ];
    };
  "parseExpression integer multiple digits" =
    parseExpression (toChars "123") == {
      value = 123;
      chars = [ ];
    };
  "parseExpression integer with trailing" =
    parseExpression (toChars "123 ") == {
      value = 123;
      chars = [ " " ];
    };
  "parseExpression integer with underscores" =
    parseExpression (toChars "1_000_000") == {
      value = 1000000;
      chars = [ ];
    };
  "parseExpression hex integer" =
    parseExpression (toChars "0x1A_2B") == {
      value = 6699;
      chars = [ ];
    };
  "parseExpression octal integer" =
    parseExpression (toChars "0o755") == {
      value = 493;
      chars = [ ];
    };
  "parseExpression binary integer" =
    parseExpression (toChars "0b1010_0101") == {
      value = 165;
      chars = [ ];
    };
  "parseExpression integer uppercase prefixes and letters" =
    parseExpression (toChars "0X1a_2B") == {
      value = 6699;
      chars = [ ];
    };
}
