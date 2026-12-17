{ ... }: {
  flake.modules.homeManager.home-video-jellyfin = { pkgs, ... }: {
    home.packages = with pkgs; [
      jellyfin-desktop
    ];
  };
}
