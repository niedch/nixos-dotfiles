{ config, ... }: {
  flake.modules.homeManager.home-media-video = { pkgs, ... }: {
    imports = with config.flake.modules.homeManager; [
      home-video-mpv
      home-video-jellyfin
    ];
  };
}
