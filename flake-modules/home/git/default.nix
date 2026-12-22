{...}: {
  flake.modules.homeManager.home-git = {
    config,
    pkgs,
    lib,
    ...
  }: let
    cfg = config.home.git;
  in {
    options.home.git = {
      auth = {
        enable = lib.mkEnableOption "GitHub CLI auth via SOPS" // {default = true;};
      };
    };

    config = lib.mkMerge [
      {
        home.packages = with pkgs; [
          git
          github-cli
        ];

        programs.git = {
          enable = true;

          settings = {
            user.name = "nic";
            user.email = "christoph.niederer99@gmail.com";
            push.autoSetupRemote = true;
            pull.rebase = true;
          };
        };
      }
      (lib.mkIf cfg.auth.enable (let
        githubTokenPath = config.sops.secrets.GITHUB_TOKEN.path;
        githubAuth = pkgs.writeShellScriptBin "github-auth" ''
          if [ -r "${githubTokenPath}" ]; then
            ${lib.getExe pkgs.github-cli} auth login --with-token < "${githubTokenPath}"
          else
            echo "github-auth: GITHUB_TOKEN secret not found at ${githubTokenPath}" >&2
            exit 1
          fi
        '';
      in {
        sops.secrets.GITHUB_TOKEN = {};

        home.packages = [githubAuth];

        # Authenticate the GitHub CLI with the sops-decrypted token after every
        # rebuild. Non-fatal: if the token is rejected (expired/revoked), log a
        # warning and continue so this can never block a rebuild.
        home.activation.githubAuth = lib.hm.dag.entryAfter ["writeBoundary"] ''
          if [ -r "${githubTokenPath}" ]; then
            ${lib.getExe githubAuth} \
              || echo "githubAuth: GITHUB_TOKEN was rejected (expired or revoked?) — run 'github-auth' after rotating it" >&2
          fi
        '';
      }))
    ];
  };
}
