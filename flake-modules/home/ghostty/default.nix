{...}: {
  flake.modules.homeManager.home-ghostty = {pkgs, ...}: let
    ghostty-start = pkgs.writeShellScriptBin "ghostty-tmux-start" (builtins.readFile ./tmux-start.sh);
    ghostty-wrapped = pkgs.writeShellScriptBin "ghostty" ''
      exec ${pkgs.ghostty}/bin/ghostty --config-file=${./ghostty.config} "$@"
    '';
  in {
    home.packages = with pkgs; [
      ghostty-wrapped
      ghostty-start
    ];
  };
}
