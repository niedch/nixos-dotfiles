{ ... }: {
  flake.modules.homeManager.home-media-music-spotify =
    { pkgs, inputs, ... }:
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      imports = [
        inputs.spicetify-nix.homeManagerModules.spicetify
      ];

      # systemd.user.services.spicetify-css-server = {
      #   Unit = {
      #     Description = "Serve Matugen CSS for Spicetify";
      #     After = [ "graphical-session.target" ];
      #   };
      #   Service = {
      #     ExecStart = "${pkgs.python3}/bin/python3 -m http.server 8765 --bind 127.0.0.1 --directory %h/.local/share/matugen-spicetify";
      #     Restart = "always";
      #   };
      #   Install = {
      #     WantedBy = [ "default.target" ];
      #   };
      # };

      programs.spicetify = {
        enable = true;
        enabledExtensions = with spicePkgs.extensions; [
          hidePodcasts
          shuffle # shuffle+ (special characters are sanitized out of extension names)
        ];
        theme = spicePkgs.themes.hazy;
        # colorScheme = "matugen";
      };
    };
}
