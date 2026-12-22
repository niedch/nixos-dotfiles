{
  config,
  lib,
  inputs,
  rootPath,
  ...
}:
let
  inherit (inputs) nixpkgs home-manager sops-nix nix-darwin nix-homebrew;
in
{
  options.flake.modules = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.lazyAttrsOf lib.types.deferredModule);
    default = { };
    description = ''
      Lower-level modules, grouped by module class (`nixos`, `homeManager`, ...).
      Set `flake.modules.<class>.<name>` from any top-level module.
    '';
  };

  options.flake.darwinConfigurations = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.raw;
    default = { };
  };

  config._module.args.mkNixosSystem = {
    modules,
    home ? null,
    user ? "nic",
    extraSpecialArgs ? { },
  }:
    nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit inputs rootPath;
      } // extraSpecialArgs;

      modules =
        modules
        ++ [
          sops-nix.nixosModules.sops
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {
              inherit inputs rootPath;
            };
            home-manager.sharedModules = [
              sops-nix.homeManagerModules.sops
              config.flake.modules.homeManager.home-matugen
            ];
          }
        ]
        ++ lib.optional (home != null) {
          home-manager.users.${user} = {
            imports = lib.toList home;
          };
        };
    };

  config._module.args.mkDarwinSystem = {
    modules,
    home ? null,
    user ? "nic",
    system ? "aarch64-darwin",
    extraSpecialArgs ? { },
  }:
    nix-darwin.lib.darwinSystem {
      specialArgs = {
        inherit inputs rootPath;
      } // extraSpecialArgs;

      modules =
        modules
        ++ [
          sops-nix.darwinModules.sops
          home-manager.darwinModules.home-manager
          nix-homebrew.darwinModules.nix-homebrew
          {
            nixpkgs.hostPlatform = lib.mkDefault system;

            # Determinate Nix installer manages Nix and the daemon
            nix.enable = false;

            system.primaryUser = lib.mkDefault user;

            users.users.${user} = {
              name = user;
              home = "/Users/${user}";
            };

            nix-homebrew.user = lib.mkDefault user;

            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {
              inherit inputs rootPath;
            };
            home-manager.sharedModules = [
              sops-nix.homeManagerModules.sops
              config.flake.modules.homeManager.home-matugen
            ];
          }
        ]
        ++ lib.optional (home != null) {
          home-manager.users.${user} = {
            imports = lib.toList home;
          };
        };
    };
}
