{...}: {
  flake.modules.homeManager.home-dux-gtk = {...}: {
    xdg.configFile."gtk-3.0/gtk.css".text = "@import 'colors.css';\n";
    xdg.configFile."gtk-4.0/gtk.css".text = "@import 'colors.css';\n";
    xdg.configFile."matugen/post-hook-scripts/gtk-themes-reload.sh" = {
      source = ./gtk-themes-reload.sh;
      executable = true;
    };

    home.matugen_template = {
      gtk3 = {
        input_path = "~/.config/matugen/templates/gtk-colors.css";
        output_path = "~/.config/gtk-3.0/colors.css";
        post_hook = ''gsettings set org.gnome.desktop.interface gtk-theme ""; if [ "{{mode}}" = "dark" ]; then gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark; else gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3; fi'';
      };

      gtk4 = {
        input_path = "~/.config/matugen/templates/gtk-colors.css";
        output_path = "~/.config/gtk-4.0/colors.css";
        post_hook = "~/.config/matugen/post-hook-scripts/gtk-themes-reload.sh";
      };
    };
  };
}
