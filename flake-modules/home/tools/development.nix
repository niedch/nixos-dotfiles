{ ... }: {
  flake.modules.homeManager.home-tools-development = { pkgs, ... }: {
    home.packages = with pkgs; [
      # For java development
      libX11
      libxext
      libxrender
      libxi
      libxtst

      # Some languages
      nodejs
      python3
      gnumake

      # Markdown viewer
      leaf-markdown-viewer
    ];
  };
}
