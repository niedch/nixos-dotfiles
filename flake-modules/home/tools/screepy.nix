{ ... }: {
  flake.modules.homeManager.home-tools-screepy = { pkgs, inputs, ... }: {
    imports = [
      inputs.screepy.homeManagerModules.default
    ];

    programs.screepy.enable = true;
  };
}
