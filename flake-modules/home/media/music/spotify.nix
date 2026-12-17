{ ... }: {
  flake.modules.homeManager.home-media-music-spotify = { pkgs, inputs, ... }:
    {
      home.packages = with pkgs; [
        spotify
      ];
    };
}
