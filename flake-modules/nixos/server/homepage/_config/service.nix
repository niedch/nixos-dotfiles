[
  {
    "Smart Home" = [
      {
        Immich = {
          icon = "immich.png";
          href = "http://dobby:2283";
          description = "Photo & Video Management";
          widget = {
            type = "immich";
            url = "http://dobby:2283";
            key = "{{HOMEPAGE_VAR_IMMICH_KEY}}";
            version = 2;
          };
        };
      }
      {
        Homebridge = {
          icon = "homebridge.png";
          href = "http://rpi:8581";
          description = "HomeKit Bridge";
          widget = {
            type = "homebridge";
            url = "http://rpi:8581";
            username = "{{HOMEPAGE_VAR_HOMEBRIDGE_USERNAME}}";
            password = "{{HOMEPAGE_VAR_HOMEBRIDGE_PASSWORD}}";
          };
        };
      }
    ];
  }
  {
    Infrastructure = [
      {
        "Samba Share" = {
          icon = "samba-server.png";
          href = "//dobby/share";
          description = "Network File Share";
        };
      }
      {
        Syncthing = {
          icon = "syncthing.png";
          href = "http://dobby:8384";
          description = "File Synchronization";
          widget = {
            type = "syncthing";
            url = "http://127.0.0.1:8384";
            key = "{{HOMEPAGE_VAR_SYNCTHING_KEY}}";
          };
        };
      }
      {
        "Nix Cache" = {
          icon = "nixos.png";
          href = "http://dobby:5000";
          description = "Harmonia Binary Cache";
          widget = {
            type = "prometheusmetric";
            url = "http://127.0.0.1:9090";
            metrics = [
              {
                label = "Narinfo Hits";
                query = "harmonia_http_requests_total{path='/{hash}.narinfo',status='200'}";
              }
              {
                label = "Narinfo Misses";
                query = "harmonia_http_requests_total{path='/{hash}.narinfo',status='404'}";
              }
              {
                label = "Nar Downloads";
                query = "harmonia_http_requests_total{path=~'/nar/.*',status='200'}";
              }
              {
                label = "Nar 404s";
                query = "harmonia_http_requests_total{path=~'/nar/.*',status='404'}";
              }
            ];
          };
        };
      }
      {
        "GitHub Runner" = {
          icon = "github.png";
          href = "https://github.com/niedch/nixos-dotfiles/actions";
          description = "Self-hosted Actions Runner";
        };
      }
      {
        "Uptime Kuma" = {
          icon = "uptime-kuma.png";
          href = "http://dobby:3001";
          description = "Uptime Kuma Instance";
        };
      }
      {
        Valheim = {
          icon = "valheim.png";
          href = "steam://connect/dobby:2457";
          target = "_self";
          description = "Dedicated Game Server";
          widget = {
            type = "gamedig";
            serverType = "valheim";
            url = "udp://127.0.0.1:2457";
          };
        };
      }
      {
        Cockpit = {
          icon = "cockpit.png";
          href = "http://dobby:9292";
          siteMonitor = "http://dobby:9292";
          description = "Server Management";
        };
      }
      {
        Paperless = {
          icon = "paperless-ngx.png";
          href = "http://dobby:28981";
          description = "Document Management";
          widget = {
            type = "paperlessngx";
            url = "http://127.0.0.1:28981";
            key = "{{HOMEPAGE_VAR_PAPERLESS_KEY}}";
          };
        };
      }
      {
        Gitea = {
          icon = "gitea.png";
          href = "http://dobby:3000";
          description = "Self-hosted Git Service";
          widget = {
            type = "gitea";
            url = "http://127.0.0.1:3000";
            key = "{{HOMEPAGE_VAR_GITEA_KEY}}";
          };
        };
      }
    ];
  }
  {
    Network = [
      {
        "A1 Router" = {
          icon = "router.png";
          href = "http://10.0.0.138";
          description = "A1 WLAN Box (DX3101-B0)";
          widget = {
            type = "uptimekuma";
            url = "http://127.0.0.1:3001";
            slug = "router";
          };
        };
      }
      {
        "Raspberry PI" = {
          icon = "raspberry-pi.png";
          description = "Raspberry PI";
          widget = {
            type = "uptimekuma";
            url = "http://127.0.0.1:3001";
            slug = "rpi";
          };
        };
      }
      {
        Thermomix = {
          icon = "mdi-pot-steam";
          description = "Thermomix";
          widget = {
            type = "uptimekuma";
            url = "http://127.0.0.1:3001";
            slug = "thermomix";
          };
        };
      }
      {
        "Speedtest Tracker" = {
          icon = "speedtest-tracker.png";
          href = "http://dobby:8080/dashboard/";
          description = "Internet Speed Monitoring";
          widget = {
            type = "speedtest";
            url = "http://dobby:8080";
            version = 2;
          };
        };
      }
    ];
  }
  {
    Dobby = [
      {
        Dobby = {
          icon = "glances.png";
          href = "http://dobby:61208";
          widget = {
            type = "glances";
            url = "http://127.0.0.1:61208";
            metric = "info";
            version = 5;
          };
        };
      }
      {
        Storage = [
          {
            "Dobby Storage" = {
              icon = "glances.png";
              href = "http://dobby:61208";
              widget = {
                type = "glances";
                url = "http://127.0.0.1:61208";
                metric = "fs:/";
                version = 5;
              };
            };
          }
          {
            "Dobby RAID" = {
              icon = "glances.png";
              href = "http://dobby:61208";
              widget = {
                type = "glances";
                url = "http://127.0.0.1:61208";
                metric = "fs:/mnt/raid";
                version = 5;
              };
            };
          }
        ];
      }
    ];
  }
  {
    "Raspberry Pi" = [
      {
        "Raspberry Pi" = {
          icon = "glances.png";
          href = "http://rpi:61208";
          widget = {
            type = "glances";
            url = "http://rpi:61208";
            metric = "info";
            version = 5;
          };
        };
      }
      {
        "RPi Storage" = {
          icon = "glances.png";
          href = "http://rpi:61208";
          widget = {
            type = "glances";
            url = "http://rpi:61208";
            metric = "fs:/";
            version = 5;
          };
        };
      }
    ];
  }
  {
    "Raspberry Pi 2" = [
      {
        "Raspberry Pi 2" = {
          icon = "glances.png";
          href = "http://rpi2:61208";
          widget = {
            type = "glances";
            url = "http://rpi2:61208";
            metric = "info";
            version = 5;
          };
        };
      }
      {
        "RPi 2 Storage" = {
          icon = "glances.png";
          href = "http://rpi2:61208";
          widget = {
            type = "glances";
            url = "http://rpi2:61208";
            metric = "fs:/";
            version = 5;
          };
        };
      }
    ];
  }
  {
    Laptop = [
      {
        Laptop = {
          icon = "glances.png";
          href = "http://laptop:61208";
          widget = {
            type = "glances";
            url = "http://laptop:61208";
            metric = "info";
            version = 5;
          };
        };
      }
      {
        "Laptop Storage" = {
          icon = "glances.png";
          href = "http://laptop:61208";
          widget = {
            type = "glances";
            url = "http://laptop:61208";
            metric = "fs:/";
            version = 5;
          };
        };
      }
    ];
  }
  {
    Desktop = [
      {
        Desktop = {
          icon = "glances.png";
          href = "http://desktop:61208";
          widget = {
            type = "glances";
            url = "http://desktop:61208";
            metric = "info";
            version = 5;
          };
        };
      }
      {
        "Desktop Storage" = [
          {
            "Desktop Storage" = {
              icon = "glances.png";
              href = "http://desktop:61208";
              widget = {
                type = "glances";
                url = "http://desktop:61208";
                metric = "fs:/";
                version = 5;
              };
            };
          }
          {
            "Desktop HDD" = {
              icon = "glances.png";
              href = "http://desktop:61208";
              widget = {
                type = "glances";
                url = "http://desktop:61208";
                metric = "fs:/media/hdd";
                version = 5;
              };
            };
          }
        ];
      }
    ];
  }
  {
    Media = [
      {
        Jellyfin = {
          href = "http://dobby:8096";
          widget = {
            type = "jellyfin";
            url = "http://127.0.0.1:8096";
            key = "{{HOMEPAGE_VAR_JELLYFIN_KEY}}";
            version = 2;
            enableBlocks = true;
          };
        };
      }
      {
        Sonarr = {
          href = "http://dobby:8989";
          widget = {
            type = "sonarr";
            url = "http://127.0.0.1:8989";
            key = "{{HOMEPAGE_VAR_SONARR_KEY}}";
            enableQueue = true;
          };
        };
      }
      {
        Radarr = {
          href = "http://dobby:7878";
          widget = {
            type = "radarr";
            url = "http://127.0.0.1:7878";
            key = "{{HOMEPAGE_VAR_RADARR_KEY}}";
            enableQueue = true;
          };
        };
      }
      {
        Prowlarr = {
          href = "http://dobby:9696";
          widget = {
            type = "prowlarr";
            url = "http://127.0.0.1:9696";
            key = "{{HOMEPAGE_VAR_PROWLARR_KEY}}";
          };
        };
      }
      {
        qBittorrent = {
          href = "http://dobby:8282";
          widget = {
            type = "qbittorrent";
            url = "http://192.168.15.1:8282";
            username = "admin";
            password = "{{HOMEPAGE_VAR_QBITTORRENT_PASSWORD}}";
          };
        };
      }
      {
        Seerr = {
          href = "http://dobby:5055";
          widget = {
            type = "seerr";
            url = "http://127.0.0.1:5055";
            key = "{{HOMEPAGE_VAR_SEERR_KEY}}";
          };
        };
      }
    ];
  }
  {
    Messages = [
      {
        Messages = {
          id = "messages";
          icon = "mdi-clipboard-text";
          href = "http://dobby:8090";
          description = "Server Messages";
          widget = {
            type = "customapi";
            url = "http://127.0.0.1:8090";
            display = "dynamic-list";
            mappings = {
              name = "name";
              label = "label";
            };
          };
        };
      }
    ];
  }
]
