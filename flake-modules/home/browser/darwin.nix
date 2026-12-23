{...}: {
  flake.modules.homeManager.home-browser-darwin = {
    pkgs,
    lib,
    ...
  }: let
    shared = import ./_webapps.nix {inherit pkgs;};

    mkDarwinWebApp = {
      name,
      url,
      sha256,
      faviconDomain ? null,
      ...
    }: let
      iconPng = shared.fetchFavicon {inherit name url sha256 faviconDomain;};
      identifier = builtins.replaceStrings [" "] ["-"] (lib.toLower name);
    in
      pkgs.stdenvNoCC.mkDerivation {
        pname = "webapp-${identifier}";
        version = "1.0.0";
        dontUnpack = true;
        nativeBuildInputs = [pkgs.imagemagick pkgs.libicns];

        installPhase = ''
          runHook preInstall

          appDir="$out/Applications/${name}.app"
          mkdir -p "$appDir/Contents/MacOS" "$appDir/Contents/Resources"

          for size in 16 32 128 256 512; do
            magick "${iconPng}" -resize ''${size}x''${size} -define png:format=png32 "icon_''${size}x''${size}.png"
          done
          png2icns "$appDir/Contents/Resources/icon.icns" \
            icon_512x512.png \
            icon_256x256.png \
            icon_128x128.png \
            icon_32x32.png \
            icon_16x16.png

          cat <<EOF > "$appDir/Contents/Info.plist"
          <?xml version="1.0" encoding="UTF-8"?>
          <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
          <plist version="1.0">
          <dict>
            <key>CFBundleExecutable</key>
            <string>launch</string>
            <key>CFBundleIconFile</key>
            <string>icon.icns</string>
            <key>CFBundleIdentifier</key>
            <string>org.nixos.webapp.${identifier}</string>
            <key>CFBundleName</key>
            <string>${name}</string>
            <key>CFBundlePackageType</key>
            <string>APPL</string>
            <key>CFBundleShortVersionString</key>
            <string>1.0.0</string>
          </dict>
          </plist>
          EOF

          cat <<EOF > "$appDir/Contents/MacOS/launch"
          #!/bin/sh
          exec ${pkgs.google-chrome}/bin/google-chrome-stable --start-maximized --app="${url}" "\$@"
          EOF
          chmod +x "$appDir/Contents/MacOS/launch"

          runHook postInstall
        '';
      };
  in {
    home.packages = map mkDarwinWebApp shared.webApps;

    programs.google-chrome = {
      enable = true;
      package = pkgs.google-chrome;

      commandLineArgs = [
        "--disable-gpu-driver-bug-workarounds"
      ];

      extensions = [
        {id = "ghmbeldphafepmbegfdlkpapadhbakde";}
      ];
    };
  };
}
