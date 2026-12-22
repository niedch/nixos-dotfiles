{ ... }: {
  flake.modules.homeManager.home-tools-development = {
    pkgs,
    lib,
    ...
  }: {
    home.packages = with pkgs;
      [
        # Some languages
        nodejs
        python3
        gnumake

        # Markdown viewer
        leaf-markdown-viewer
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        # For java development
        libX11
        libxext
        libxrender
        libxi
        libxtst
      ];
  };
}
