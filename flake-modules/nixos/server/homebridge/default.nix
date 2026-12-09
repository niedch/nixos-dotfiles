{...}: {
  flake.modules.nixos.server-homebridge = {pkgs, config, lib, ...}: let
    cfg = config.services.homebridge-toggles;

    homebridgeScripts = pkgs.runCommand "homebridge-scripts" {} ''
      mkdir -p $out
      cp ${./qbittorrent_toggle.sh} $out/qbittorrent_toggle.sh
      chmod +x $out/*
    '';

    # Root helper that toggles power to all USB ports via uhubctl. Cmd4 calls
    # this via sudo, because controlling hub port power is root-only.
    usbToggleScript = pkgs.writeShellScript "usb-toggle" ''
      ACTION=$1
      CHAR=$3
      VALUE=$4
      HUB="${cfg.usb.hub}"
      PORT="${cfg.usb.port}"

      if [ "$ACTION" = "Set" ] && [ "$CHAR" = "On" ]; then
        if [ "$VALUE" = "1" ]; then
          ${pkgs.uhubctl}/bin/uhubctl -l "$HUB" -p "$PORT" -a 1
        else
          ${pkgs.uhubctl}/bin/uhubctl -l "$HUB" -p "$PORT" -a 0
        fi
      elif [ "$ACTION" = "Get" ] && [ "$CHAR" = "On" ]; then
        if ${pkgs.uhubctl}/bin/uhubctl -l "$HUB" -p "$PORT" 2>/dev/null | grep -q "Port $PORT:.*off"; then
          echo 0
        else
          echo 1
        fi
      fi
    '';

    usbAccessory = {
      type = "Switch";
      name = cfg.usb.name;
      on = if cfg.usb.defaultOn then "TRUE" else "FALSE";
      state_cmd = "/run/wrappers/bin/sudo -n ${usbToggleScript}";
      polling = [
        {
          characteristic = "on";
          interval = 60;
        }
      ];
    };

    downloaderAccessory = {
      type = "Switch";
      name = cfg.downloader.name;
      on = if cfg.downloader.defaultOn then "TRUE" else "FALSE";
      state_cmd = "QBIT_HOST='${cfg.downloader.host}' bash /var/lib/homebridge/scripts/qbittorrent_toggle.sh";
      polling = [
        {
          characteristic = "on";
          interval = 60;
        }
      ];
    };

    accessories =
      lib.optionals (cfg.usb != null) [usbAccessory]
      ++ lib.optionals (cfg.downloader != null) [downloaderAccessory];
  in {
    options.services.homebridge-toggles = {
      enable = lib.mkEnableOption "Homebridge Cmd4 toggle switches";

      bridgeUsername = lib.mkOption {
        type = lib.types.str;
        description = "HomeKit bridge username (unique MAC-format address).";
      };

      bridgePin = lib.mkOption {
        type = lib.types.str;
        description = "HomeKit bridge pairing PIN (XXX-XX-XXX).";
      };

      usb = lib.mkOption {
        type = lib.types.nullOr (lib.types.submodule {
          options = {
            hub = lib.mkOption {
              type = lib.types.str;
              default = "1-1";
              description = "uhubctl hub location (1-1 on Raspberry Pi 3B+).";
            };
            port = lib.mkOption {
              type = lib.types.str;
              default = "2";
              description = "uhubctl port that gates all USB ports (port 2 on Raspberry Pi 3B+).";
            };
            name = lib.mkOption {
              type = lib.types.str;
              default = "USB Ports";
              description = "HomeKit accessory name.";
            };
            defaultOn = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Whether the switch starts in the on state.";
            };
          };
        });
        default = null;
        description = "Optional USB port power toggle accessory.";
      };

      downloader = lib.mkOption {
        type = lib.types.nullOr (lib.types.submodule {
          options = {
            host = lib.mkOption {
              type = lib.types.str;
              default = "http://dobby:8282";
              description = "qBittorrent Web API base URL.";
            };
            name = lib.mkOption {
              type = lib.types.str;
              default = "Downloader";
              description = "HomeKit accessory name.";
            };
            defaultOn = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Whether the switch starts in the on state.";
            };
          };
        });
        default = null;
        description = "Optional qBittorrent download toggle accessory.";
      };
    };

    config = lib.mkIf cfg.enable (lib.mkMerge [
      {
        services.homebridge = {
          enable = true;
          openFirewall = true;
          settings = {
            bridge = {
              username = cfg.bridgeUsername;
              pin = cfg.bridgePin;
            };
            platforms = [
              {
                platform = "Cmd4";
                name = "Cmd4";
                inherit accessories;
              }
            ];
          };
        };

        services.avahi = {
          enable = true;
          nssmdns4 = true;
          settings.publish = {
            "disable-publishing" = false;
            "publish-addresses" = true;
            "publish-workstation" = true;
          };
        };

        systemd.tmpfiles.rules = [
          "L+ /var/lib/homebridge/scripts - - - - ${homebridgeScripts}"
        ];

        systemd.services.homebridge.preStart = ''
          if [ ! -d "${config.services.homebridge.pluginPath}/homebridge-cmd4" ]; then
            sudo -u homebridge ${pkgs.nodejs}/bin/npm --prefix ${builtins.dirOf config.services.homebridge.pluginPath} install --no-save --ignore-scripts homebridge-cmd4 || true
          fi
        '';

        systemd.services.homebridge.serviceConfig.TimeoutStartSec = 600;
        systemd.services.homebridge.path = [pkgs.curl pkgs.coreutils];
      }

      (lib.mkIf (cfg.usb != null) {
        security.sudo.extraRules = [
          {
            users = [config.services.homebridge.user];
            commands = [
              {command = "${usbToggleScript} *"; options = ["NOPASSWD"];}
            ];
          }
        ];

        systemd.services.usb-default-off = {
          description = "Turn off all USB ports at boot (default off)";
          after = ["sysinit.target"];
          before = ["homebridge.service"];
          wantedBy = ["multi-user.target"];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          script = ''
            ${pkgs.uhubctl}/bin/uhubctl -l ${cfg.usb.hub} -p ${cfg.usb.port} -a 0
          '';
        };
      })

      (lib.mkIf (cfg.downloader != null) {
        sops.secrets."qbittorrent/password" = {
          owner = config.services.homebridge.user;
        };
      })
    ]);
  };
}
