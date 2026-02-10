{ lib }:

let
  sublist = lib.lists.sublist;
in
rec {
  parseDecimal = chars: null;

  parse = chars: throw "NOT IMPLEMENTED: numeric literals";
  # parse = chars: let
  #   firstTwo = lib.strings.concatStrings (sublist 0 2 chars);
  # in {
  #   "0b" = null;
  #   "0o" = null;
  #   "0x" = null;
  # }.${lib.strings.toLower firstTwo} or parseDecimal chars;
}
