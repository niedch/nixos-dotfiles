{ ... }: {
  flake.modules.homeManager.home-steam-theme = { config, ... }: {
    home.file.".steam/steam/millennium/themes/steam-enhanced".source = builtins.fetchGit {
      url = "https://github.com/NVHT/Steam-Enhanced.git";
      rev = "abf2b6628ba20d52d5af2631e9250bccaa9d6e5b";
    };

    home.file.".steam/steam/millennium/themes/graphite".source = builtins.fetchGit {
      url = "https://github.com/sluhtie/graphite-steam.git";
      rev = "7708fd57d44dcbd4dfb816abe7b92bb51b3ecf92";
    };

    home.matugen_template.graphite = {
      input_path = "~/.config/matugen/templates/graphite.css";
      output_path = "~/.config/millennium/quick.css";
    };
  };
}
