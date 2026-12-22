{
  config,
  mkDarwinSystem,
  ...
}: {
  flake.darwinConfigurations.macbook = mkDarwinSystem {
    modules = [
      config.flake.modules.darwin.common
      ../../hosts/macbook
    ];
    home = config.flake.modules.homeManager.home-darwin;
    # Override user if your macOS account name differs from "nic":
    # user = "your-macos-username";
  };
}
