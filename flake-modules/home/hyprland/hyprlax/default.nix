{...}: {
  flake.modules.homeManager.home-hyprland-hyprlax = { pkgs, ... }: let
    python = pkgs.python3.withPackages (ps: [ ps.pillow ]);
    fontFile = "${pkgs.dejavu_fonts}/share/fonts/truetype/DejaVuSans-Bold.ttf";
    timeOverlay = pkgs.writeShellScriptBin "hyprlax-time-overlay" ''
      exec ${python}/bin/python3 ${./time_overlay.py} \
        --hyprlax ${pkgs.hyprlax}/bin/hyprlax \
        --font ${fontFile} \
        --out "$HOME/.cache/hyprlax/time_overlay.png" \
        --size 220 \
        --position center \
        --y-offset -150 \
        "$@"
    '';
  in {
    home.packages = [ pkgs.hyprlax timeOverlay ];

    systemd.user.services.hyprlax = {
      Unit = {
        Description = "hyprlax parallax wallpaper daemon";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        Type = "simple";
        ExecStart = "${pkgs.hyprlax}/bin/hyprlax --config ${./hyprlax.toml}";
        Restart = "on-failure";
        RestartSec = 5;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    systemd.user.services.hyprlax-time-overlay = {
      Unit = {
        Description = "hyprlax time overlay";
        After = [ "hyprlax.service" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${timeOverlay}/bin/hyprlax-time-overlay";
      };
    };

    systemd.user.timers.hyprlax-time-overlay = {
      Unit = {
        Description = "Update hyprlax time overlay every minute";
      };
      Timer = {
        OnCalendar = "minutely";
        Unit = "hyprlax-time-overlay.service";
        Persistent = true;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };
  };
}
