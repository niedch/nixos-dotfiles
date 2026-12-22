{...}: {
  flake.modules.homeManager.home-media-docs-obsidian = {pkgs, ...}: {
    home.packages = with pkgs; [
      obsidian
    ];

    home.matugen_template.obsidian = {
      input_path = "~/.config/matugen/templates/obsidian.css";
      output_path = "~/Projects/obsidian-vault/.obsidian/snippets/matugen.css";
    };
  };
}
