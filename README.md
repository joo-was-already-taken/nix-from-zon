# nix-from-zon
A Nix library that parses *Zig Object Notation (ZON)* into native Nix data structures. This allows you to easily read `build.zig.zon` files within your Nix expressions, making it easier to package Zig projects by extracting dependencies and metadata directly from the source.

## Use Cases
Although [zon2nix](https://github.com/nix-community/zon2nix) covers the needs of most ziglings, `nix-from-zon` is useful for accessing package metadata from Nix code, which `zon2nix` doesn't facilitate. The most significant use case is accessing the package version from `build.zig.zon` to use it inside `mkDerivation` or other Nix expressions.

## API
Takes a ZON string and returns a corresponding Nix value analogous to `builtins.fromJSON`.
```nix
let
  inherit (nix-from-zon.lib) fromZON;
  data = fromZON ''
    .{
      .name = "demo",
      .dependencies = .{
        .zls = .{
          .url = "https://...",
        },
      },
      .paths = .{ "src", "README.md" },
    }
  '';
in
  # data is:
  # {
  #   name = "demo";
  #   dependencies = {
  #     zls = { url = "https://..."; };
  #   };
  #   paths = [ "src" "README.md" ];
  # }
```

## Supported Features
- [x] Structs `.{ .a = false }` -> `{ a = false; }`
- [x] Tuples `.{ 1, 2 }` -> `[ 1 2 ]`
- [-] Strings &emsp;<- *github really should have a pending marker*
    - [x] Basic strings with `\t`, `\n`, `\r`
    - [ ] Byte and unicode values (`\x`, `\u`)
- [x] Booleans
- [x] Null
- [x] `nan` and `inf`: `{ _type = "float"; value = "nan"; }`
- [x] Enums `.foo` -> `{ _type = "enum"; value = "foo"; }`
- [x] Quoted identifiers `@"foo"`
- [-] Numbers
    - [x] Integers
    - [ ] Floats
- [ ] Multiline strings
- [x] Comments (they are simply ignored)

## Development
To run the test suite:
```bash
nix flake check
```
