{...}: {
  flake.modules.homeManager.home-nvim = {config, pkgs, lib, ...}: let
    cfg = config.home.nvim;
    nvim-wrapped = pkgs.writeShellScriptBin "nvim" ''
      export NVIM_CONF=${./nvim-config}
      exec ${pkgs.neovim}/bin/nvim --cmd "set runtimepath^=$NVIM_CONF" -u "$NVIM_CONF/init.lua" "$@"
    '';
  in {
    options.home.nvim = {
      lsp = {
        enable = lib.mkEnableOption "LSP support in Neovim" // {default = true;};
      };
    };

    config = {
      home.packages = with pkgs;
        [
          nvim-wrapped
          ripgrep
          gcc
          tree-sitter
          jq
          curl
        ]
        ++ lib.optionals cfg.lsp.enable [
          nodejs
          nixfmt
          go
          cargo
          rustc
          python3
          vscode-langservers-extracted
        ];

      home.file.".config/nvim-lsp-enabled" = lib.mkIf cfg.lsp.enable {
        text = "";
      };
    };
  };
}
