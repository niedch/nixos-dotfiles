{...}: {
  flake.modules.homeManager.home-tmux = {pkgs, ...}: let
    tmux-sessionizer = pkgs.writeShellScriptBin "tmux-sessionizer.sh" (builtins.readFile ./tmux-sessionizer.sh);
    tmux-popup = pkgs.writeShellScriptBin "tmux-popup.sh" (builtins.readFile ./tmux-popup.sh);
    tmux-opener = pkgs.writeShellScriptBin "tmux-opener.sh" (builtins.readFile ./tmux-opener.sh);
    tmux-wrapped = pkgs.writeShellScriptBin "tmux" ''
      export TMUX_CONF=${./tmux.conf}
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
  };
}
