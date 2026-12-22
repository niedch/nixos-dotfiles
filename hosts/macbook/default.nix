{...}: {
  networking.hostName = "macbook";
  networking.computerName = "macbook";
  networking.localHostName = "macbook";

  time.timeZone = "Europe/Vienna";

  # Add host-specific overrides, homebrew casks/brews, or custom modules here.
  # Note: system.stateVersion, primaryUser, and base defaults are configured
  # in flake-modules/darwin/common/ and flake-modules/_lib/default.nix.
}
