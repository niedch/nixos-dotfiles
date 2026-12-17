{ ... }: {
  flake.modules.homeManager.home-media-music-spotifast =
    { pkgs, inputs, ... }:
    {
      home.packages = [
        inputs.spotifast.packages."${pkgs.stdenv.hostPlatform.system}".spotifast
      ];
    };
}
