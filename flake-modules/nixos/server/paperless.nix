{ ... }: {
  flake.modules.nixos.server-paperless = {
    config,
    pkgs,
    lib,
    ...
  }: let
    mediaDir = config.services.paperless.mediaDir;
    remoteBase = "G-Drive:Paperless";

    postFailed = pkgs.writeShellScript "paperless-gdrive-sync-failed" ''
      /run/current-system/sw/bin/post-homepage-message-board "Paperless Google Drive sync failed" error
    '';
  in {
    sops.secrets."paperless/admin_password" = {
      owner = "root";
      group = "root";
      mode = "0400";
    };

    services.paperless = {
      enable = true;
      address = "0.0.0.0";
      passwordFile = config.sops.secrets."paperless/admin_password".path;

      dataDir = "/var/lib/paperless";
      mediaDir = "/var/lib/paperless/media";
      consumptionDir = "/var/lib/paperless/consume";

      settings = {
        PAPERLESS_FILENAME_FORMAT = "{{ correspondent }}/{{ created_year }}/{{ created_year }}.{{ created_month }}.{{ created_day }} - {{ title }}";
        # Optional: omit directories/parts when a placeholder is unset (instead of "none")
        PAPERLESS_FILENAME_FORMAT_REMOVE_NONE = true;
      };
    };

    systemd.services.paperless-gdrive-sync = lib.mkIf config.sops.enable {
      description = "Sync Paperless documents to Google Drive";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      onFailure = [ "paperless-gdrive-sync-failure.service" ];
      serviceConfig = {
        Type = "oneshot";
        RuntimeDirectory = "paperless-gdrive-sync";
        RuntimeDirectoryMode = "0700";
      };
      path = [
        pkgs.coreutils
        pkgs.rclone
      ];
      script = ''
        CONF="$RUNTIME_DIRECTORY/rclone.conf"
        install -m 0600 "${config.sops.secrets.rclone-config.path}" "$CONF"

        for sub in archive originals; do
          src="${mediaDir}/documents/$sub"
          if [ -d "$src" ]; then
            rclone sync "$src" "${remoteBase}/$sub" \
              --config "$CONF" \
              --fast-list
          fi
        done
      '';
    };

    systemd.services.paperless-gdrive-sync-failure = lib.mkIf config.sops.enable {
      description = "Post Paperless Google Drive sync failure to message board";
      after = [ "message-board.service" ];
      wants = [ "message-board.service" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = postFailed;
      };
    };

    systemd.timers.paperless-gdrive-sync = lib.mkIf config.sops.enable {
      description = "Hourly sync of Paperless documents to Google Drive";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "hourly";
        Persistent = true;
        RandomizedDelaySec = "5m";
      };
    };

    networking.firewall.allowedTCPPorts = [ 28981 ];
  };
}
