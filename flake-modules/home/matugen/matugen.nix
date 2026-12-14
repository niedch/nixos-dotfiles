{...}: {
  flake.modules.homeManager.home-matugen = { lib, pkgs, ... }: {
    home.packages = with pkgs; [
      matugen
      adw-gtk3
    ];

    xdg.configFile."matugen/config.toml".source = ./config.toml;
    xdg.configFile."matugen/templates".source = ./templates;
    xdg.configFile."matugen/post-hook-scripts/gtk-themes-reload.sh" = {
      source = ./post-hook-scripts/gtk-themes-reload.sh;
      executable = true;
    };
    xdg.configFile."gtk-3.0/gtk.css".text = "@import 'colors.css';\n";
    xdg.configFile."gtk-4.0/gtk.css".text = "@import 'colors.css';\n";
  };
}
