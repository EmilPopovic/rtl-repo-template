{
  description = "";

  nixConfig = {
    extra-substituters = [ "https://nix-cache.fossi-foundation.org" ];
    extra-trusted-public-keys = [
      "nix-cache.fossi-foundation.org:3+K59iFwXqKsL7BNu6Guy0v+uTlwsxYQxjspXzqLYQs="
    ];
  };

  inputs = {
    nix-eda.url = "github:fossi-foundation/nix-eda";
    nixpkgs.follows = "nix-eda/nixpkgs";
    nixpkgs-slang.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, nixpkgs-slang, nix-eda }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in {
      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ nix-eda.overlays.default ];
          };
          sv-lang = nixpkgs-slang.legacyPackages.${system}.sv-lang;
          yosys-full = nix-eda.packages.${system}.yosysFull;
        in {
          default = pkgs.mkShell {
            name = "default-dev-shell";
            packages = (with pkgs; [
              iverilog
              verilator
              bender
              gtkwave
              openocd
              uv
              haskellPackages.sv2v
            ]) ++ [
              yosys-full
            ];
          };
        });
    };
}
