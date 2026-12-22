{...}: {
  flake.modules.homeManager.home-zsh = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.home.zsh;
    secrets = config.sops.secrets;
  in {
    options.home.zsh = {
      secrets = {
        enable = lib.mkEnableOption "SOPS secrets in Zsh" // {default = true;};
      };
    };

    config = {
      sops.secrets = lib.mkIf cfg.secrets.enable {
        GEMINI_API_KEY = {};
        GOOGLE_GENERATIVE_AI_API_KEY = {};
        OPENCODE_GO = {};
        NPM_TOKEN = {};
      };

      home.packages = with pkgs; [
        fzf
      ];

      programs.zsh = {
        enable = true;
        oh-my-zsh = {
          enable = true;
          theme = "robbyrussell";
          plugins = [
            "git"
          ];
        };
        autosuggestion.enable = true;
        initContent = ''
          export MANPATH="/usr/local/man:$MANPATH"
          export LANG=en_US.UTF-8
          export EDITOR='nvim'

          export DISABLE_MAGIC_FUNCTIONS="true"
          export DISABLE_AUTO_TITLE="true"
          export DISABLE_UNTRACKED_FILES_DIRTY="true"

          ${lib.optionalString cfg.secrets.enable ''
            export GEMINI_API_KEY="$(cat "${secrets.GEMINI_API_KEY.path}")"
            export GOOGLE_GENERATIVE_AI_API_KEY="$(cat "${secrets.GOOGLE_GENERATIVE_AI_API_KEY.path}")"
            export OPENCODE_GO="$(cat "${secrets.OPENCODE_GO.path}")"
            export NPM_TOKEN="$(cat "${secrets.NPM_TOKEN.path}")"
          ''}

          source $HOME/.config/zsh/homes.sh
          for f in $HOME/.config/zsh/*.sh; do
              name=$(basename "$f")
              [[ $name == "install.sh" || $name == "ohmyzsh.sh" ]] && continue
              source "$f"
          done
          source <(fzf --zsh)
        '';
      };

      xdg.configFile."zsh".source = ./zsh-config;
    };
  };
}
