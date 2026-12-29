{config, ...}: let
  nixosModules = config.flake.modules.nixos;
in {
  flake.modules.nixos.server-homepage = {config, ...}: {
    imports = with nixosModules; [
      server-homepage-prometheus
      server-homepage-kuma
      server-homepage-speedtest-tracker
      server-homepage-message-board
    ];

    sops.secrets.HOMEPAGE_ENV = {
      owner = "root";
      group = "root";
      mode = "0400";
      restartUnits = ["homepage-dashboard.service"];
    };

    services.homepage-dashboard = {
      enable = true;
      openFirewall = true;
      listenPort = 8082;
      allowedHosts = "dobby:8082,localhost:8082,127.0.0.1:8082";

      environmentFiles = [
        config.sops.secrets.HOMEPAGE_ENV.path
      ];

      customCSS = ''
        #messages .service-container > div {
          max-height: 20rem;
          overflow-y: auto;
        }
      '';

      settings = import ./_config/layout.nix;
      widgets = import ./_config/widget.nix;
      services = import ./_config/service.nix;
    };
  };
}
