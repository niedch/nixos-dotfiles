{...}: {
  flake.modules.homeManager.home-ghostty = {pkgs, ...}: let
    ghosttyPkg =
      if pkgs.stdenv.hostPlatform.isDarwin
      then pkgs.ghostty-bin
      else pkgs.ghostty;
    platformConfig =
      if pkgs.stdenv.hostPlatform.isDarwin
      then ./ghostty-darwin.config
      else ./ghostty-linux.config;
    ghostty-start = pkgs.writeShellScriptBin "ghostty-tmux-start" (builtins.readFile ./tmux-start.sh);
  in {
    home.packages = [
      ghosttyPkg
      ghostty-start
    ];

    home.matugen_template.ghostty = {
      input_path = "~/.config/matugen/templates/ghostty.ini";
      output_path = "~/.local/state/matugen/ghostty.conf";
    };

    xdg.configFile."ghostty/config".text =
      builtins.readFile ./ghostty.config
      + "\n"
      + builtins.readFile platformConfig;
  };
}
