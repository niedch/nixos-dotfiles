{...}: {
  flake.modules.homeManager.home-tools-btop = {pkgs, ...}: {
    programs.btop = {
      enable = true;
      package = pkgs.btop.override {cudaSupport = true;};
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
  };
}
