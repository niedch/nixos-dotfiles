{...}: {
  flake.modules.homeManager.home-tmux = {pkgs, ...}: let
    tmuxConf =
      if pkgs.stdenv.hostPlatform.isDarwin
      then ./tmux-darwin.conf
      else ./tmux.conf;
    tmux-sessionizer = pkgs.writeShellScriptBin "tmux-sessionizer.sh" (builtins.readFile ./tmux-sessionizer.sh);
    tmux-popup = pkgs.writeShellScriptBin "tmux-popup.sh" (builtins.readFile ./tmux-popup.sh);
    tmux-opener = pkgs.writeShellScriptBin "tmux-opener.sh" (builtins.readFile ./tmux-opener.sh);
    tmux-wrapped = pkgs.writeShellScriptBin "tmux" ''
      export TMUX_CONF=${tmuxConf}
      exec ${pkgs.tmux}/bin/tmux -f "$TMUX_CONF" "$@"
    '';
  in {
    home.packages = with pkgs; [
      tmux-wrapped
      tmux-sessionizer
      tmux-popup
      tmux-opener
      yq
      elinks
    ];

    home.matugen_template.tmux = {
      input_path = "~/.config/matugen/templates/tmux-colors.conf";
      output_path = "~/.local/state/matugen/tmux.conf";
      post_hook = "tmux source-file ~/.local/state/matugen/tmux.conf 2>/dev/null || true";
    };
  };
}
