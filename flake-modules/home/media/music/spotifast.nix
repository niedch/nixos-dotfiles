{ ... }: {
  flake.modules.homeManager.home-media-music-spotifast =
    { pkgs, ... }:
    let
      version = "0.18.0";
      pname = "spotifast";

      src = pkgs.fetchurl {
        url = "https://github.com/crmne/spotifast/releases/download/v${version}/spotifast-${version}-x86_64.AppImage";
        hash = "sha256-UH9rAbU0eqsDwRthc2VBReaRD+hiRDN+29JXEowCNKs=";
      };

      appimageContents = pkgs.appimageTools.extract {
        inherit pname version src;
      };
    in
    {
      home.packages = [
        (pkgs.appimageTools.wrapType2 {
          inherit pname version src;

          extraInstallCommands = ''
            install -m 444 -D ${appimageContents}/spotifast.desktop $out/share/applications/spotifast.desktop
            install -m 444 -D ${appimageContents}/spotifast.svg $out/share/icons/hicolor/scalable/apps/spotifast.svg
            substituteInPlace $out/share/applications/spotifast.desktop \
              --replace-fail 'Exec=spotifast' "Exec=$out/bin/spotifast"
          '';
        })
      ];

      home.matugen_template.spotifast = {
        input_path = "~/.config/matugen/templates/spotifast.json";
        output_path = "~/.config/spotifast/themes/matugen.json";
      };
    };
}
