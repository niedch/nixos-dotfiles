{
  config,
  inputs,
  mkNixosSystem,
  ...
}: {
  flake.nixosConfigurations.dobby = mkNixosSystem {
    modules = [
      config.flake.modules.nixos.common
      config.flake.modules.nixos.common-syncthing
      inputs.nixos-hardware.nixosModules.common-pc-ssd
      config.flake.modules.nixos.server-openssh
      config.flake.modules.nixos.server-immich
      config.flake.modules.nixos.server-nix-cache
      config.flake.modules.nixos.server-samba
      config.flake.modules.nixos.server-github-runner
      config.flake.modules.nixos.server-gameserver
      inputs.speedtest-tracker.nixosModules.default
      inputs.nixflix.nixosModules.default
      config.flake.modules.nixos.server-homepage
      config.flake.modules.nixos.server-nixflix
      config.flake.modules.nixos.server-gittea
      config.flake.modules.nixos.server-deploy-nodes
      config.flake.modules.nixos.server-cockpit
      config.flake.modules.nixos.server-paperless
      ../../hosts/dobby
      ({...}: {
        services.deploy-nodes = {
          enable = true;
          nodes = ["raspberry-pi" "raspberry-pi2" "dobby"];
          schedule = "04:00";
        };
      })
    ];
    home = config.flake.modules.homeManager.home-server;
  };
}
