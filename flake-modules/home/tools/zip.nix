{ ... }: {
  flake.modules.homeManager.home-tools-zip = { pkgs, ... }: {
    home.packages = with pkgs; [
      unzip
    ];
  };
}
