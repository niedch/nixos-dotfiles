{...}: {
  flake.modules.homeManager.home-tools-btop = {pkgs, ...}: {
    programs.btop = {
      enable = true;
      package =
        if pkgs.stdenv.hostPlatform.isLinux
        then pkgs.btop.override {cudaSupport = true;}
        else pkgs.btop;
      settings = {
        color_theme = "matugen";
        vim_keys = true;
        proc_sorting = "pid";
        proc_tree = true;
        show_disks = false;
        net_sync = false;
        save_config_on_exit = false;
      };
    };

    home.matugen_template.btop = {
      input_path = "~/.config/matugen/templates/btop.theme";
      output_path = "~/.local/state/matugen/btop.theme";
      post_hook = "mkdir -p ~/.config/btop/themes; ln -nfs ~/.local/state/matugen/btop.theme ~/.config/btop/themes/matugen.theme; pkill -USR2 btop || true";
    };
  };
}
