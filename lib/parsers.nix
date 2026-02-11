{ lib }:

let
  sublist = lib.lists.sublist;
  findFirst = lib.lists.findFirst;
  findFirstIndex = lib.lists.findFirstIndex;
  fromChars = lib.strings.concatStrings;
  sublistFrom = start: list: sublist start (builtins.length list) list;
  whitespace = [
    " "
    "\t"
    "\n"
    "\r"
  ];
in
rec {
  skipWhitespace =
    chars:
    let
      nonWhiteIdx = findFirstIndex (c: !builtins.elem c whitespace) (builtins.length chars) chars;
    in
    sublistFrom nonWhiteIdx chars;
  skipComment =
    chars:
    if
      sublist 0 2 chars == [
        "/"
        "/"
      ]
    then
      let
        endLineIdx = findFirstIndex (
          c:
          builtins.elem c [
            "\n"
            "\r"
          ]
        ) null chars;
      in
      sublistFrom endLineIdx chars
    else
      chars;
  nextChars =
    chars:
    let
      charsAfterSkip = skipWhitespace (skipComment chars);
    in
    if builtins.length chars == builtins.length charsAfterSkip then chars else nextChars charsAfterSkip;

  parseKeyword =
    chars:
    let
      keywords = {
        "true" = true;
        "false" = false;
        "null" = null;
        "nan" = {
          _type = "float";
          value = "nan";
        };
        "inf" = {
          _type = "float";
          value = "inf";
        };
      };
      keywordsList = lib.attrsets.mapAttrsToList (key: val: { inherit key val; }) keywords;
      maybeNonAlphaIdx = findFirstIndex (c: builtins.match "[a-z]" c == null) null chars;
      nonAlphaIdx = if maybeNonAlphaIdx == null then builtins.length chars else maybeNonAlphaIdx;
      word = lib.strings.concatStrings (sublist 0 nonAlphaIdx chars);
      keyword = findFirst (kw: word == kw.key) null keywordsList;
    in
    if keyword == null then
      throw "Unknown keyword: '${word}'"
    else
      {
        value = keyword.val;
        chars = sublistFrom (builtins.stringLength keyword.key) chars;
      };

  parseNumber = (import ./numbers.nix { inherit lib; }).parse;

  inherit (import ./strings.nix { inherit lib; })
    parseCharRest
    parseStringRest
    parseMultilineStringRest
    ;

  parseStructTupleRest =
    chars:
    let
      wsChars = nextChars chars;
      char = builtins.head wsChars;
    in
    if char == "}" then
      {
        value = [ ];
        chars = sublistFrom 1 wsChars;
      }
    else if char != "." || (builtins.length wsChars > 1 && builtins.elemAt wsChars 1 == "{") then
      parseTupleRest wsChars
    else
      let
        firstIdent = parseEnum wsChars;
        charsAfterFirstIdent = nextChars firstIdent.chars;
        nextChar = builtins.head charsAfterFirstIdent;
      in
      if nextChar == "=" then
        let
          restChars = nextChars (sublistFrom 1 charsAfterFirstIdent);
        in
        parseStructRestWithoutIdent restChars firstIdent.value.value
      else if nextChar == "," then
        let
          result = parseTupleRest (nextChars (sublistFrom 1 charsAfterFirstIdent));
        in
        {
          value = [ firstIdent.value ] ++ result.value;
          chars = result.chars;
        }
      else if nextChar == "}" then
        {
          value = [ firstIdent.value ];
          chars = sublistFrom 1 charsAfterFirstIdent;
        }
      else
        throw "Expected either '=', ',' or '}', found '${nextChar}'";

  parseTupleRest =
    chars:
    let
      wsChars = nextChars chars;
    in
    if builtins.head wsChars == "}" then
      {
        value = [ ];
        chars = sublistFrom 1 wsChars;
      }
    else
      let
        expr = parseExpression wsChars;
        charsAfterExpr = nextChars expr.chars;
        char = builtins.head charsAfterExpr;
      in
      if char == "," then
        let
          result = parseTupleRest (nextChars (sublistFrom 1 charsAfterExpr));
        in
        {
          value = [ expr.value ] ++ result.value;
          chars = result.chars;
        }
      else if char == "}" then
        {
          value = [ expr.value ];
          chars = sublistFrom 1 charsAfterExpr;
        }
      else
        throw "Expected either ',' or '}', found '${char}'";

  parseStructRestWithoutIdent =
    exprChars: ident:
    let
      expr = parseExpression exprChars;
      chars = nextChars expr.chars;
      char = builtins.head chars;
    in
    if char == "," then
      let
        result = parseStructRest (nextChars (sublistFrom 1 chars));
      in
      {
        value = lib.attrsets.unionOfDisjoint { ${ident} = expr.value; } result.value;
        chars = result.chars;
      }
    else if char == "}" then
      {
        value = {
          ${ident} = expr.value;
        };
        chars = sublistFrom 1 chars;
      }
    else
      throw "Expected either ',' or '}', found '${char}'";

  parseStructRest =
    charsMaybeWhitespace:
    let
      chars = nextChars charsMaybeWhitespace;
    in
    if builtins.head chars == "}" then
      {
        value = { };
        chars = sublistFrom 1 chars;
      }
    else
      let
        ident = parseEnum chars;
        charsAfterIdent = nextChars ident.chars;
      in
      if builtins.head charsAfterIdent == "=" then
        let
          restChars = nextChars (sublistFrom 1 charsAfterIdent);
        in
        parseStructRestWithoutIdent restChars ident.value.value
      else
        throw "Expected '=', found ${builtins.head charsAfterIdent}";

  parseEnum =
    charsMaybeWhitespace:
    let
      chars = nextChars charsMaybeWhitespace;
    in
    if builtins.head chars == "." then parseEnumRest (sublistFrom 1 chars) else throw "Expected '.'";

  parseEnumRest =
    chars:
    let
      char = builtins.head chars;
    in
    if builtins.match "[a-zA-Z_]" char != null then
      let
        isIdentChar = c: builtins.match "[a-zA-Z0-9_]" c != null;
        length = findFirstIndex (c: !isIdentChar c) (builtins.length chars) chars;
      in
      {
        value = {
          _type = "enum";
          value = fromChars (sublist 0 length chars);
        };
        chars = sublistFrom length chars;
      }
    else if char == "@" then
      if builtins.elemAt chars 1 == "\"" then
        let
          result = parseStringRest (sublistFrom 2 chars);
        in
        {
          value = {
            _type = "enum";
            value = result.value;
          };
          chars = result.chars;
        }
      else
        parseEnumRest (sublist 1 chars)
    else
      throw "Invalid identifier character: '${builtins.head chars}'";

  parseExpression =
    charsMaybeWhitespace:
    let
      chars = nextChars charsMaybeWhitespace;
      char = builtins.head chars;
    in
    if chars == [ ] then
      throw "Expected an expression, found end of file"
    else if char == "." then
      if (builtins.elemAt chars 1) == "{" then
        parseStructTupleRest (sublistFrom 2 chars)
      else
        parseEnumRest (sublistFrom 1 chars)
    else if char == "\"" then
      parseStringRest (sublistFrom 1 chars)
    else if char == "'" then
      parseCharRest (sublistFrom 1 chars)
    else if
      sublist 0 2 chars == [
        "\\"
        "\\"
      ]
    then
      parseMultilineStringRest (sublistFrom 2 chars)
    else if builtins.match "[0-9]" char != null then
      parseNumber chars
    else
      parseKeyword chars;
}
