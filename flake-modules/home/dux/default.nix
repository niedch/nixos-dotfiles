{ config, inputs, ... }: {
  flake.modules.homeManager.home-dux = { lib, ... }: {
    imports = [
      inputs.dms.homeModules.dank-material-shell
      inputs.dux-calendar.homeModules.dank-calendar
      inputs.dms-plugin-registry.homeModules.default
      config.flake.modules.homeManager.home-dux-calendar
      config.flake.modules.homeManager.home-dux-cursor
      config.flake.modules.homeManager.home-dux-wallpapers
      config.flake.modules.homeManager.home-dux-airpods
      config.flake.modules.homeManager.home-dux-screepy
      config.flake.modules.homeManager.home-dux-gtk
    ];

    home.sessionVariables.DMS_HIDE_TRAYIDS = "librepods,openpods";

    xdg.configFile."dms/koyagani-theme.json".source = ./koyagani-theme.json;
    services.librepods.enable = true;

    programs.dank-material-shell = {
      enable = true;
      systemd = {
        enable = true;
        restartIfChanged = true;
      };

      managePluginSettings = true;
      settings = lib.importJSON ./settings.json;

      plugins = {
        librepods.enable = true;

        hiddenBar = {
          enable = true;
          settings = {
            autoExpand = true;
            hoverDelay = 100;
            autoCollapse = true;
            collapseDelay = 2;
            animateCollapse = true;
            animDuration = 220;
            widgetSelectionMode = "whitelist";
            widgetWhitelist = [ "dankActions:variant_screenshot" ];
          };
        };

        dankActions = {
          enable = true;
          settings = {
            variants = [
              {
                id = "variant_screenshot";
                name = "Screepy";
                icon = "screenshot_frame";
                displayText = "Screenshot";
                clickCommand = "screepy open";
                showIcon = true;
                showText = true;
              }
            ];
          };
        };

        dankCalendarAgenda = {
          enable = true;
          settings = {
            dynamicWidth = true;
            barContentWidth = 120;
          };
        };

        oebbTimetable = {
          enable = true;
          src = builtins.fetchGit {
            url = "https://github.com/niedch/dms-obb-timetable.git";
            rev = "519efc1b1411688424034426803f73441222c233";
          };

          settings = {
            mode = "connection";
            pollInterval = "60";
            connectionsJson = builtins.toJSON [
              {
                id = "morning";
                from = {
                  id = "1131505";
                  name = "Blindenmarkt b.Amstetten";
                };
                to = {
                  id = "1290401";
                  name = "Wien Hbf (U)";
                };
                start = "06:00";
                end = "09:00";
              }
              {
                id = "afternoon";
                from = {
                  id = "1290401";
                  name = "Wien Hbf (U)";
                };
                to = {
                  id = "1131505";
                  name = "Blindenmarkt b.Amstetten";
                };
                start = "15:00";
                end = "18:00";
              }
            ];
            trackedStopsJson = "[]";
          };
        };
      };

      session = {
        isLightMode = false;
        wallpaperPath = "/home/nic/.config/dms/wallpapers/background_4.jpg";
        wallpaperCyclingFolderPath = "/home/nic/.config/dms/wallpapers";
      };

      clipboardSettings = {
        maxHistory = 25;
        maxEntrySize = 5242880;
        autoClearDays = 1;
        clearAtStartup = true;
        disabled = false;
        disableHistory = false;
        disablePersist = true;
      };
    };
  };
}
