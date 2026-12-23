{...}: {
  flake.modules.homeManager.home-browser = {
    pkgs,
    lib,
    ...
  }: let
    shared = import ./_webapps.nix {inherit pkgs;};

    mkWebApp = {
      name,
      url,
      sha256,
      faviconDomain ? null,
      description ? null,
      comment ? description,
      ...
    }: let
      iconPath = shared.fetchFavicon {inherit name url sha256 faviconDomain;};
    in
      {
        inherit name;
        exec = "${pkgs.google-chrome}/bin/google-chrome-stable --start-maximized --app=${url}";
        icon = "${iconPath}";
        terminal = false;
        type = "Application";
        categories = ["Network" "WebBrowser"];
      }
      // lib.optionalAttrs (comment != null) {
        inherit comment;
      };
  in {
    xdg.desktopEntries = builtins.listToAttrs (map (app: {
        name = app.name;
        value = mkWebApp app;
      })
      shared.webApps);

    programs.google-chrome = {
      enable = true;
      package = pkgs.google-chrome;

      commandLineArgs = [
        "--ignore-gpu-blocklist"
        "--enable-gpu-rasterization"
        "--ozone-platform-hint=auto"
        "--enable-features=UseSkiaRenderer,VaapiVideoDecoder,VaapiVideoEncoder,UseMultiPlaneFormatForSoftwareOverlayVideo,WebRTCPipeWireCapturer,WaylandWindowDecorations"
        "--disable-gpu-driver-bug-workarounds"
      ];
    };
  };
}
