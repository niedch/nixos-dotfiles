{ config, ... }: {
  flake.modules.homeManager.home-noctalia-plugins = {...}: {
    imports = [
      config.flake.modules.homeManager.home-noctalia-plugins-airpods
      config.flake.modules.homeManager.home-noctalia-plugins-herdr
      config.flake.modules.homeManager.home-noctalia-plugins-meeting-bar
      config.flake.modules.homeManager.home-noctalia-plugins-presentation-mode
      config.flake.modules.homeManager.home-noctalia-plugins-screen-recorder
    ];
  };
}
