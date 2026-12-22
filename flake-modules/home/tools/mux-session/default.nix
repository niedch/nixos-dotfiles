{...}: {
  flake.modules.homeManager.home-tools-mux-session = {
    config,
    inputs,
    pkgs,
    ...
  }: let
    mux-session = import ./mux-session.pkg.nix {
      inherit pkgs;
      mux-session = inputs.mux-session.packages.${pkgs.stdenv.hostPlatform.system}.default;
      homeDirectory = config.home.homeDirectory;
    };
  in {
    home.packages = [ mux-session ];
  };
}
