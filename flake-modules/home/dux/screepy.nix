{ ... }: {
  flake.modules.homeManager.home-dux-screepy = { inputs, ... }: {
    imports = [
      inputs.screepy.homeManagerModules.default
    ];

    programs.screepy.enable = true;

    home.matugen_template.screepy = {
      input_path = "~/.config/matugen/templates/screepy.toml";
      output_path = "~/.config/screepy/config.toml";
      post_hook = "screepy reload 2>/dev/null || true";
    };
  };
}
