{
  config,
  lib,
  ...
}: {
  flake.modules.darwin.common = {pkgs, ...}: {
    imports = with config.flake.modules.darwin; [
      common-system
      common-homebrew
      common-fonts
      common-unfree
    ];

    # Baseline system utilities
    environment.systemPackages = with pkgs; [
      git
      curl
      vim
      nh
    ];

    # nix-darwin state version (use 6 if current in locked nix-darwin, otherwise 5)
    system.stateVersion = lib.mkDefault 6;
  };
}
