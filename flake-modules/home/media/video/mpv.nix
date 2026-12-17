{ ... }: {
  flake.modules.homeManager.home-video-mpv = { pkgs, ... }: {
    home.packages = with pkgs; [
      mpv
    ];

    xdg.configFile = {
      "mpv/mpv.conf".source = ./config/mpv.conf;
      "mpv/input.conf".source = ./config/input.conf;
      "mpv/script-opts/osc.conf".source = ./config/script-opts/osc.conf;
    };

    xdg.mime.enable = true;
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "video/mp4" = "mpv.desktop";
        "video/mpeg" = "mpv.desktop";
        "video/x-matroska" = "mpv.desktop";
        "video/webm" = "mpv.desktop";
        "video/x-msvideo" = "mpv.desktop";
        "video/quicktime" = "mpv.desktop";
        "video/x-flv" = "mpv.desktop";
        "video/ogg" = "mpv.desktop";
        "video/3gpp" = "mpv.desktop";
        "video/avi" = "mpv.desktop";
      };
    };
  };
}
