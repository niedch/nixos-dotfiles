{...}: {
  flake.modules.homeManager.home-agents-opencode = {
    config,
    pkgs,
    ...
  }: let
    opencode = pkgs.writeShellScriptBin "opencode" ''
      export OPENCODE_DISABLE_AUTOUPDATE=1
      if [ -z "''${OPENCODE_GO:-}" ] && [ -r "${config.sops.secrets.OPENCODE_GO.path}" ]; then
        export OPENCODE_GO="$(cat "${config.sops.secrets.OPENCODE_GO.path}")"
      fi
      if [ -z "''${GEMINI_API_KEY:-}" ] && [ -r "${config.sops.secrets.GEMINI_API_KEY.path}" ]; then
        export GEMINI_API_KEY="$(cat "${config.sops.secrets.GEMINI_API_KEY.path}")"
      fi
      if [ -z "''${GOOGLE_GENERATIVE_AI_API_KEY:-}" ] && [ -r "${config.sops.secrets.GOOGLE_GENERATIVE_AI_API_KEY.path}" ]; then
        export GOOGLE_GENERATIVE_AI_API_KEY="$(cat "${config.sops.secrets.GOOGLE_GENERATIVE_AI_API_KEY.path}")"
      fi
      exec ${pkgs.opencode}/bin/opencode "$@"
    '';
  in {
    sops.secrets = {
      OPENCODE_GO = {};
      GEMINI_API_KEY = {};
      GOOGLE_GENERATIVE_AI_API_KEY = {};
    };

    home.packages = [
      opencode
      pkgs.jq
    ];

    xdg.configFile."opencode" = {
      source = ./config;
      recursive = true;
    };
  };
}
