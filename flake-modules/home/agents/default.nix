{config, ...}: {
  flake.modules.homeManager.home-agents = {...}: {
    imports = with config.flake.modules.homeManager; [
      home-agents-opencode
    ];
  };
}
