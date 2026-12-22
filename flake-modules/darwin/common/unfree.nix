{ ... }: {
  flake.modules.darwin.common-unfree = { ... }: {
    nixpkgs.config.allowUnfree = true;
  };
}
