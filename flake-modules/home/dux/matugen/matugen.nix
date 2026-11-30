{...}: {
  flake.modules.homeManager.home-dux-matugen = { lib, pkgs, ... }: {
    home.packages = with pkgs; [
      matugen
    ];

    xdg.configFile."matugen/config.toml".source = ./config.toml;
    xdg.configFile."matugen/templates".source = ./templates;
  };
}
