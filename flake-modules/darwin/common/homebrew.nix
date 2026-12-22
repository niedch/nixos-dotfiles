{ ... }: {
  flake.modules.darwin.common-homebrew = { pkgs, ... }: {
    nix-homebrew = {
      enable = true;
      enableRosetta = pkgs.stdenv.hostPlatform.isAarch64;
      autoMigrate = true;
    };

    homebrew = {
      enable = true;
      onActivation = {
        autoUpdate = true;
        upgrade = true;
        cleanup = "none"; # Safe default: avoids removing unmanaged/pre-existing apps
      };
      brews = [ ];
      casks = [ ];
    };
  };
}
