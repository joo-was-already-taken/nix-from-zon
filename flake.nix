{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      createTestDerivations =
        { pkgs }:
        tests:
        pkgs.lib.mapAttrs (
          name: assertion:
          pkgs.runCommandLocal "test-${pkgs.lib.strings.sanitizeDerivationName name}" { } ''
            touch $out
            echo 'test ${name}'
            exit ${if assertion then "0" else "1"}
          ''
        ) tests;
    in
    {
      lib = import ./lib { inherit (nixpkgs) lib; };

      checks = lib.genAttrs supportedSystems (
        system:
        let
          zonLib = import ./lib { inherit lib; };
          parsers = import ./lib/parsers.nix { inherit lib; };

          parsersTests = import ./tests/test-parsers.nix { inherit lib parsers; };
          numbersTests = import ./tests/test-numbers.nix { inherit lib parsers; };
          fullTests = import ./tests/test-from-zon.nix { inherit lib zonLib; };

          pkgs = import nixpkgs { inherit system; };
        in
        lib.attrsets.unionOfDisjoint (createTestDerivations { inherit pkgs; } parsersTests) (
          lib.attrsets.unionOfDisjoint (createTestDerivations { inherit pkgs; } numbersTests) (
            createTestDerivations { inherit pkgs; } fullTests
          )
        )
      );

      devShells = lib.genAttrs supportedSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              pkgs.nixfmt
            ];
          };
        }
      );
    };
}
