{ config, ... }:
let
  hmModules = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.home-darwin =
    {
      config,
      rootPath,
      ...
    }:
    {
      imports = with hmModules; [
        home-tools
        home-nvim
        home-tmux
        home-zsh
        home-mise
        home-git
        home-ssh
        home-agents
        home-ghostty
      ];

      programs.home-manager.enable = true;
      home.stateVersion = "26.05";

      # Wire SOPS secrets into ~/.config/sops-nix/secrets/ for macOS user sessions
      sops = {
        defaultSopsFile = rootPath + "/secrets/secrets.yaml";
        age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
      };
    };
}
