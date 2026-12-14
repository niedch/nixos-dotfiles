{ config, inputs, ... }: {
  flake.modules.homeManager.home-noctalia = { pkgs, ... }: {
    imports = [
      inputs.noctalia.homeModules.default
      config.flake.modules.homeManager.home-noctalia-wallpapers
      config.flake.modules.homeManager.home-noctalia-plugins
    ];

    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      x11.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 16;
    };

    programs.noctalia = {
      enable = true;
    };

    xdg.configFile."noctalia/config.toml" = {
      source = ./config.toml;
    };
  };
}
