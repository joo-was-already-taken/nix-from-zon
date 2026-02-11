{ lib, zonLib }:

let
  inherit (zonLib) fromZON;
  throws = expr: !(builtins.tryEval (builtins.deepSeq expr expr)).success;

  complexZon = ''
    .{
      .name = "example-project",
      .version = "1.0.0",
      .dependencies = .{
        .zig = .{
          .url = "https://example.com/zig.tar.gz",
          .hash = "12345",
        },
        .zls = .{ // LSP server for Zig
          .url = "https://example.com/zls.tar.gz",
          .lazy = true,
        },
      },
      .paths = .{
        "build.zig",
        "build.zig.zon",
        "src",
      },
    }
  '';

  expectedComplex = {
    name = "example-project";
    version = "1.0.0";
    dependencies = {
      zig = {
        url = "https://example.com/zig.tar.gz";
        hash = "12345";
      };
      zls = {
        url = "https://example.com/zls.tar.gz";
        lazy = true;
      };
    };
    paths = [
      "build.zig"
      "build.zig.zon"
      "src"
    ];
  };
in {
  "fromZON parses complex multi-line zon" = fromZON complexZon == expectedComplex;
}
