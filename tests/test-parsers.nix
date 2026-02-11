{ lib, parsers }:

let
  toChars = lib.strings.stringToCharacters;
  fromChars = lib.strings.concatStrings;
  throws = expr: !(builtins.tryEval (builtins.deepSeq expr expr)).success;
in
with parsers;
{
  "skipWhitespace removes leading whitespace" =
    fromChars (skipWhitespace (toChars "  hello  ")) == "hello  ";
  "skipWhitespace handles empty string" = fromChars (skipWhitespace (toChars "")) == "";
  "skipWhitespace handles only whitespace" = fromChars (skipWhitespace (toChars "   ")) == "";

  "parseKeyword exhaustive" =
    parseKeyword (toChars "true") == {
      value = true;
      chars = [ ];
    };
  "parseKeyword true" =
    parseKeyword (toChars "true rest") == {
      value = true;
      chars = toChars " rest";
    };
  "parseKeyword false" =
    parseKeyword (toChars "false, more") == {
      value = false;
      chars = toChars ", more";
    };
  "parseKeyword null" =
    parseKeyword (toChars "null\n") == {
      value = null;
      chars = toChars "\n";
    };
  "parseKeyword nan" =
    parseKeyword (toChars "nan\n") == {
      value = {
        _type = "float";
        value = "nan";
      };
      chars = toChars "\n";
    };
  "parseKeyword inf" =
    parseKeyword (toChars "inf\n") == {
      value = {
        _type = "float";
        value = "inf";
      };
      chars = toChars "\n";
    };
  "parseKeyword unknown" = throws (parseKeyword (toChars "hello"));

  "parseStringRest simple" =
    parseStringRest (toChars "hello\"") == {
      value = "hello";
      chars = [ ];
    };
  "parseStringRest escape" =
    parseStringRest (toChars "\\n\\t\\\\\\\"\"") == {
      value = "\n\t\\\"";
      chars = [ ];
    };
  "parseStringRest empty" =
    parseStringRest (toChars "\"") == {
      value = "";
      chars = [ ];
    };
  "parseStringRest remainder" =
    parseStringRest (toChars "foo\"bar") == {
      value = "foo";
      chars = toChars "bar";
    };
  "parseStringRest mixed escape" =
    parseStringRest (toChars "foo\\nbar\"") == {
      value = "foo\nbar";
      chars = [ ];
    };
  "parseStringRest invalid escape" = throws (parseStringRest (toChars "\\z\""));

  "parseCharRest simple" =
    parseCharRest (toChars "a'") == {
      value = "a";
      chars = [ ];
    };
  "parseCharRest escape" =
    parseCharRest (toChars "\\n'") == {
      value = "\n";
      chars = [ ];
    };
  "parseCharRest quote" =
    parseCharRest (toChars "\\''") == {
      value = "'";
      chars = [ ];
    };
  "parseCharRest too long throws" = throws (parseCharRest (toChars "aa'"));

  "parseEnum simple" =
    parseEnum (toChars ".foo") == {
      value = {
        _type = "enum";
        value = "foo";
      };
      chars = [ ];
    };
  "parseEnum trailing" =
    parseEnum (toChars ".foo bar") == {
      value = {
        _type = "enum";
        value = "foo";
      };
      chars = toChars " bar";
    };
  "parseEnum quoted" =
    parseEnum (toChars ".@\"foo\"") == {
      value = {
        _type = "enum";
        value = "foo";
      };
      chars = [ ];
    };
  "parseEnum quoted with space" =
    parseEnum (toChars ".@\"foo bar\"") == {
      value = {
        _type = "enum";
        value = "foo bar";
      };
      chars = [ ];
    };
  "parseEnum quoted with escape" =
    parseEnum (toChars ".@\"foo\\nbar\"") == {
      value = {
        _type = "enum";
        value = "foo\nbar";
      };
      chars = [ ];
    };

  "parseExpression enum" =
    parseExpression (toChars ".foo") == {
      value = {
        _type = "enum";
        value = "foo";
      };
      chars = [ ];
    };
  "parseExpression empty struct/tuple" =
    parseExpression (toChars ".{}") == {
      value = [ ];
      chars = [ ];
    };
  "parseExpression empty struct/tuple with space" =
    parseExpression (toChars ".{ }") == {
      value = [ ];
      chars = [ ];
    };
  "parseExpression struct single" =
    parseExpression (toChars ".{ .a = true }") == {
      value = {
        a = true;
      };
      chars = [ ];
    };
  "parseExpression tuple single" =
    parseExpression (toChars ".{ true }") == {
      value = [ true ];
      chars = [ ];
    };
  "parseExpression tuple multiple" =
    parseExpression (toChars ".{ true, false }") == {
      value = [
        true
        false
      ];
      chars = [ ];
    };
  "parseExpression tuple nested" =
    parseExpression (toChars ".{ true, .{ false } }") == {
      value = [
        true
        [ false ]
      ];
      chars = [ ];
    };
  "parseExpression struct multiple" =
    parseExpression (toChars ".{ .a = true, .b = false }") == {
      value = {
        a = true;
        b = false;
      };
      chars = [ ];
    };
  "parseExpression struct nested" =
    parseExpression (toChars ".{ .a = .{ .b = false } }") == {
      value = {
        a = {
          b = false;
        };
      };
      chars = [ ];
    };
  "parseExpression struct in tuple" =
    parseExpression (toChars ".{ .{ .a = true }, false }") == {
      value = [
        { a = true; }
        false
      ];
      chars = [ ];
    };
  "parseExpression struct whitespace" =
    parseExpression (toChars ".{  .a  =  true  ,  .b  =  false  }") == {
      value = {
        a = true;
        b = false;
      };
      chars = [ ];
    };
  "parseExpression tuple whitespace" =
    parseExpression (toChars ".{  true  ,  false  }") == {
      value = [
        true
        false
      ];
      chars = [ ];
    };

  "test comment" =
    parseExpression (toChars ".{ .a = \"1\", // comment \n .b = \"2\" }") == {
      value = {
        a = "1";
        b = "2";
      };
      chars = [ ];
    };
  "test comment at start" =
    parseExpression (toChars "/// start comment \n .{ .a = \"1\" }") == {
      value = {
        a = "1";
      };
      chars = [ ];
    };
}
