{...}: {
  flake.modules.homeManager.home-matugen = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.home.matugen;
    tomlFormat = pkgs.formats.toml {};
    cleanTemplate = tmpl:
      lib.filterAttrs (_: v: v != null) {
        inherit (tmpl) input_path output_path post_hook;
      };
    matugenConfig = {
      config = {
        version_check = false;
      };
      templates = lib.mapAttrs (_: cleanTemplate) config.home.matugen_template;
    };
  in {
    options.home.matugen.enable = lib.mkEnableOption "Matugen color scheme generator";

    options.home.matugen_template = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          input_path = lib.mkOption {
            type = lib.types.str;
            description = "Path to the Matugen template input file.";
          };
          output_path = lib.mkOption {
            type = lib.types.str;
            description = "Path where Matugen writes the rendered template.";
          };
          post_hook = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Optional shell command run after rendering the template.";
          };
        };
      });
      default = {};
      description = "Matugen template entries merged into matugen/config.toml.";
    };

    config = lib.mkIf cfg.enable {
      home.packages = [pkgs.matugen];

      xdg.configFile."matugen/config.toml".source =
        tomlFormat.generate "matugen-config.toml" matugenConfig;
      xdg.configFile."matugen/templates".source = ./templates;
    };
  };
}
