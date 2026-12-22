# Hosts

Hosts compose features by name. Each host is a top-level module in `flake-modules/hosts/` that produces a `nixosConfigurations.<host>` entry via the `mkNixosSystem` helper (or a `darwinConfigurations.<host>` entry via `mkDarwinSystem`).

## Current hosts

| flake attribute | hostname | system        | role                               |
|-----------------|----------|---------------|------------------------------------|
| `desktop`       | `desktop`| x86_64-linux  | desktop                            |
| `laptop`        | `laptop` | x86_64-linux  | desktop (Dell Precision)           |
| `dobby`         | `dobby`  | x86_64-linux  | server                             |
| `raspberry-pi`  | `rpi`    | aarch64-linux | minimal server / homebridge        |
| `macbook`       | `macbook`| aarch64-darwin| macOS workstation (Apple Silicon)  |

## Host composition

### NixOS Host

```nix
# flake-modules/hosts/desktop.nix
{config, mkNixosSystem, ...}: {
  flake.nixosConfigurations.desktop = mkNixosSystem {
    modules = [
      config.flake.modules.nixos.common
      config.flake.modules.nixos.common-syncthing
      config.flake.modules.nixos.desktop
      ../../hosts/desktop        # host-local hardware config
    ];
    home = config.flake.modules.homeManager.home-desktop;
  };
}
```

- `modules` lists NixOS features (by name) plus the host-local `../../hosts/<host>` module (hardware configuration, power tuning).
- `home` references a home-manager profile bundle (`home-desktop` or `home-server`).
- `raspberry-pi` deliberately selects individual `common-*` features rather than the `common` bundle (it omits docker, binfmt, glances, lunix, syncthing).

### Darwin (macOS) Host

```nix
# flake-modules/hosts/macbook.nix
{config, mkDarwinSystem, ...}: {
  flake.darwinConfigurations.macbook = mkDarwinSystem {
    modules = [
      config.flake.modules.darwin.common
      ../../hosts/macbook        # host-local overrides & homebrew config
    ];
    home = config.flake.modules.homeManager.home-darwin;
    # user = "your-username";   # optional override if different from "nic"
  };
}
```

- `modules` lists `flake.modules.darwin.*` features plus the host-local `../../hosts/<host>` module.
- `home` references `config.flake.modules.homeManager.home-darwin` (or a list of Home Manager modules).
- `mkDarwinSystem` sets up nix-darwin, `nix-homebrew`, sops-nix, and Home Manager, propagating `user` (default `"nic"`) across `system.primaryUser`, `users.users`, `nix-homebrew.user`, and Home Manager.

## Adding a host

### Adding a NixOS host

1. Create `hosts/<host>/` with `default.nix` + `hardware-configuration.nix` (generate with `nixos-generate-config`).
2. Create `flake-modules/hosts/<host>.nix` composing the features you want using `mkNixosSystem`.
3. If it should be deployable via deploy-rs, add a node to `flake-modules/outputs/deploy.nix`.
4. Add the host's age key as a recipient in `.sops.yaml` and re-encrypt `secrets/secrets.yaml` (see `docs/setup-sops.md`).
5. Rebuild: `sudo nixos-rebuild switch --flake .#<host>`.

### Adding a Darwin (macOS) host

1. Create `hosts/<host>/default.nix` with host-local settings (hostname, time zone, host-specific Homebrew brews/casks).
2. Create `flake-modules/hosts/<host>.nix` composing features using `mkDarwinSystem` (see `flake-modules/hosts/macbook.nix`).
3. Set up the age key directly with `age-keygen` into `~/.config/sops/age/keys.txt`, add the public key to `.sops.yaml`, and re-encrypt `secrets/secrets.yaml`.
4. Follow the complete step-by-step onboarding guide in `docs/setup-macos.md`.
5. Bootstrap: `sudo nix run nix-darwin -- switch --flake .#<host>` (or day-to-day: `mise run darwin-switch <host>`).
