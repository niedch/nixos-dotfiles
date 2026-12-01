{
  description = "Multi-host NixOS dotfiles and configuration";

  outputs =
    { self, ... }@args:
    let
      inputs =
        (import ./.tack) {
          overrides = args.tackOverrides or { };
        }
        // { inherit self; };
      lib = inputs.nixpkgs.lib;
    in
    inputs.flake-parts.lib.mkFlake {
      self = self // { inherit inputs; };
      inherit inputs;
    } {
      systems = [ "x86_64-linux" ];

      imports = [
        ./flake-modules/_lib

        (inputs.import-tree.filterNot
          (lib.hasSuffix ".pkg.nix")
          ./flake-modules)
      ];

      _module.args.rootPath = ./.;
    };
}
