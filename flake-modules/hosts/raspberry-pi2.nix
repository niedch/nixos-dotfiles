{config, mkNixosSystem, inputs, ...}: {
  flake.nixosConfigurations.raspberry-pi2 = mkNixosSystem {
    modules = [
      inputs.nixos-hardware.nixosModules.raspberry-pi-3
      config.flake.modules.nixos.common-sops
      config.flake.modules.nixos.common-users
      config.flake.modules.nixos.common-cache-config
      config.flake.modules.nixos.common-nix-gc
      config.flake.modules.nixos.common-unfree
      config.flake.modules.nixos.common-glances
      config.flake.modules.nixos.common-message-board-client
      config.flake.modules.nixos.server-openssh
      config.flake.modules.nixos.server-homebridge
      ../../hosts/rpi2
      ({pkgs, ...}: {
        # dix enables `nh os switch --target-host` remote diffing. The Pis
        # skip the `common` bundle, so dix is added here explicitly.
        environment.systemPackages = [pkgs.dix];
        services.homebridge-toggles = {
          enable = true;
          bridgeUsername = "02:3D:E3:CE:30:02";
          bridgePin = "031-45-154";
          usb = {targets = [{hub = "1-1"; ports = "2";}];};
        };
      })
    ];
    home = config.flake.modules.homeManager.home-server;
  };
}
