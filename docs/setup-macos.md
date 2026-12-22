# macOS (nix-darwin) setup

This document guides you through onboarding an Apple Silicon Mac (`macbook`) using Determinate Nix, `nix-darwin`, `nix-homebrew`, Home Manager, and SOPS.

---

## 1. Prerequisites on a Fresh Mac

Before bootstrapping Nix and `nix-darwin`, complete these one-time system requirements.

### Xcode Command Line Tools

Open Terminal and run:

```bash
xcode-select --install
```

Follow the GUI prompt to finish installation. Verify the install path:

```bash
xcode-select -p
# Expected output: /Library/Developer/CommandLineTools
```

### Rosetta 2

`nix-homebrew` enables Rosetta 2 on Apple Silicon (`enableRosetta = true`) so x86 Homebrew formulae and casks run seamlessly. Install it and accept the license:

```bash
softwareupdate --install-rosetta --agree-to-license
```

### Determinate Nix Installer

Install Nix using the [Determinate Systems Nix installer](https://determinate.systems/nix-installer/):

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

> **Note:** The Determinate Nix installer manages the Nix daemon and `/etc/nix/nix.conf`. For this reason, `mkDarwinSystem` in `flake-modules/_lib/default.nix` explicitly sets `nix.enable = false` to prevent `nix-darwin` from conflicting with the Determinate daemon manager.

### Clone the Repository

Close your terminal and open a fresh shell so Nix is in your `$PATH`. Then clone the repository into `~/Projects/nixos-dotfiles`:

```bash
mkdir -p ~/Projects
cd ~/Projects
git clone https://github.com/niedch/nixos-dotfiles.git
cd nixos-dotfiles
```

---

## 2. Customize Host & User Account

Check your macOS username and architecture:

```bash
whoami
uname -m
```

The system architecture should report `arm64` (`aarch64-darwin` in Nix).

### Username Configuration

By default, the flake assumes user `nic`. If your macOS account name differs:

Edit `flake-modules/hosts/macbook.nix` and uncomment `user`:

```nix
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
    user = "<your-macos-username>"; # <-- uncomment and set to your whoami
  };
}
```

The `mkDarwinSystem` builder helper in `flake-modules/_lib/default.nix` automatically propagates `user` to:
- `system.primaryUser`
- `users.users.${user}` (with home set to `/Users/${user}`)
- `nix-homebrew.user`
- Home Manager (`home-manager.users.${user}`)

### Hostname & Machine Details

Edit `hosts/macbook/default.nix` to customize your computer name, hostname, or timezone:

```nix
{...}: {
  networking.hostName = "macbook";
  networking.computerName = "macbook";
  networking.localHostName = "macbook";

  time.timeZone = "Europe/Vienna";
}
```

To use a different configuration name instead of `macbook`:
1. Rename directory `hosts/macbook/` to `hosts/<host>/`.
2. Rename file `flake-modules/hosts/macbook.nix` to `flake-modules/hosts/<host>.nix` and change `flake.darwinConfigurations.macbook` to `flake.darwinConfigurations.<host>`.
3. Stage the new files with `git add` so Nix flakes can read them.

---

## 3. SOPS / age Secrets Setup

Secrets like GitHub tokens, API keys, and private SSH keys are stored in `secrets/secrets.yaml` encrypted via SOPS and age.

> **IMPORTANT:** On Linux hosts, the age key is derived from an SSH key via `ssh-to-age`. On macOS, `home-ssh` deploys your SSH keys (`~/.ssh/id_ed25519` and `~/.ssh/git_ed25519`) from SOPS. To avoid colliding with or overwriting `~/.ssh/id_ed25519` during the initial switch, generate your age key **directly** using `age-keygen` into `~/.config/sops/age/keys.txt`.

### Step 3.1: Generate the age Key on the Mac

Run the following commands on your Mac:

```bash
mkdir -p ~/.config/sops/age
nix shell nixpkgs#age -c age-keygen -o ~/.config/sops/age/keys.txt
chmod 600 ~/.config/sops/age/keys.txt
nix shell nixpkgs#age -c age-keygen -y ~/.config/sops/age/keys.txt
```

The last command outputs your public age key (starting with `age1...`). Copy this key string.

### Step 3.2: Authorize the Key on an Existing Machine

On an existing machine that is already authorized to decrypt `secrets/secrets.yaml` (e.g. `laptop` or `desktop`):

1. Edit `.sops.yaml` to add the Mac's public key anchor in `keys:` and reference it under `key_groups`:

```yaml
keys:
  - &admin_nic age1jamvvkqedtd5x2gx72723k5ad77zmqxvgy42e3l0quvf7n9dgdgsj66a6g
  - &host_laptop age1z4mv8yv6xaht54e9a4ryyg4z6dvf26ngz4zdtvn62mrxp2ewuadqlnc8dz
  - &host_vm age16q0t68ehuldfkmqte2kpa9pj4hpjdh05fnczqr0wgrzqy4up8swq74ar8g
  - &host_rpi age1zpq27cmrclffrh6jyuxnnfwtafuqvdgl7tartcdystgzxm6eue7sgatuyr
  - &host_rpi2 age1ska2ncmc5946wg2tz9prlgcks8kl3wn7q2ldjzmts467ntwgs42snpk508
  - &host_dobby age1nmp02p66tanun20d72fvr59fslfnadktl7faxha3nghq22437f9qlkwa93
  - &host_desktop age1l93rkfps2r74elnnnt5f8k2welfsq5372rtfn889mvsp6f405ayqnpj988
  - &host_macbook <AGE_PUBLIC_KEY> # <-- add your age1... key here

creation_rules:
  - path_regex: ^secrets/secrets\.yaml$
    key_groups:
      - age:
          - *admin_nic
          - *host_laptop
          - *host_vm
          - *host_rpi
          - *host_dobby
          - *host_desktop
          - *host_rpi2
          - *host_macbook # <-- add here
```

2. Re-encrypt secrets with the new key:

```bash
nix shell nixpkgs#sops -c sops updatekeys secrets/secrets.yaml
```

3. Commit and push the updated files:

```bash
git add .sops.yaml secrets/secrets.yaml
git commit -m "secrets: add age key for macbook"
git push
```

### Step 3.3: Verify Decryption on the Mac

Back on the Mac, pull the changes and verify that decryption works:

```bash
git pull
SOPS_AGE_KEY_FILE=~/.config/sops/age/keys.txt nix shell nixpkgs#sops -c sops -d secrets/secrets.yaml > /dev/null
```

If this command completes silently with exit code `0`, the key is working.

> **Secret Paths:**
> - User secrets (API keys, tokens) are decrypted by `home-darwin` into `~/.config/sops-nix/secrets/` (e.g., `~/.config/sops-nix/secrets/GITHUB_TOKEN`).
> - SSH keys are decrypted by `home-ssh` into `~/.ssh/id_ed25519` and `~/.ssh/git_ed25519`.

---

## 4. Initial Bootstrap Switch (`nix-darwin`)

Before running the initial `nix-darwin` switch, prevent collisions with existing macOS shell profile files.

### Back Up Conflicting System Shell Files

`nix-darwin` manages `/etc/zshrc` and `/etc/bashrc`. If Apple's default files are present without the `nix-darwin` header, the switch will abort. Back them up:

```bash
sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin 2>/dev/null || true
sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin 2>/dev/null || true
```

### Run the Bootstrap Switch

Execute the initial bootstrap using `nix run nix-darwin`:

```bash
sudo nix run nix-darwin -- switch --flake .#macbook
```

This builds the system configuration, installs Homebrew through `nix-homebrew`, applies macOS defaults, activates Home Manager for your user, and links system binaries into `/run/current-system/sw/bin`.

### Finalize Activation

After the switch finishes:
1. Open a fresh terminal (or restart your terminal application).
2. For complete effect (macOS system defaults like dock/finder, Touch ID PAM for sudo, and full environment variables), log out of macOS and log back in.

Test Touch ID authentication in your new shell:
```bash
sudo ls
```
A Touch ID prompt should appear in your terminal.

---

## 5. Day-to-Day Workflow

After bootstrap, `darwin-rebuild` and `nh` are installed on your PATH. Use `mise` tasks or direct commands for day-to-day updates.

### Rebuilding & Switching Configurations

Using mise (recommended):
```bash
mise run darwin-switch
# Or target a specific host name:
mise run darwin-switch macbook
```

Using `nh`:
```bash
nh darwin switch . -H macbook
```

Using `darwin-rebuild`:
```bash
sudo darwin-rebuild switch --flake .#macbook
```

### Dry-Run & Building Without Switching

Build the configuration without activating:
```bash
mise run darwin-build
# Or:
nh darwin build . -H macbook
```

### Updating Flake Inputs

Update locked dependencies:
```bash
mise run update
# Equivalent to:
nix flake update
```

---

## 6. Adding Custom Darwin & Home Manager Modules

Thanks to the dendritic architecture, every file under `flake-modules/` is automatically discovered by `import-tree`.

> **Note:** Whenever you create a new `.nix` file, always stage it with `git add <file>` so Nix flakes recognize it.

### Adding a nix-darwin System Module

1. Create a module file, for example `flake-modules/darwin/my-feature/default.nix`:

```nix
{...}: {
  flake.modules.darwin.my-feature = {pkgs, ...}: {
    # System-level configuration
    environment.systemPackages = [ pkgs.bat ];
    system.defaults.dock.tilesize = 48;
  };
}
```

2. Import the module:
   - For all Macs: add `my-feature` to the list in `flake-modules/darwin/common/default.nix`.
   - For `macbook` only: import `config.flake.modules.darwin.my-feature` in `flake-modules/hosts/macbook.nix`:

```nix
modules = [
  config.flake.modules.darwin.common
  config.flake.modules.darwin.my-feature
  ../../hosts/macbook
];
```

### Adding a Home Manager Module for macOS

1. Create a module file, for example `flake-modules/home/my-tool/default.nix`:

```nix
{...}: {
  flake.modules.homeManager.home-my-tool = {pkgs, ...}: {
    home.packages = [ pkgs.ripgrep ];
    programs.zsh.shellAliases.rg = "ripgrep";
  };
}
```

2. Import it:
   - Shared across macOS sessions: add `home-my-tool` to the imports in `flake-modules/home/darwin.nix`.
   - Host-specific: pass a list in `flake-modules/hosts/macbook.nix`:

```nix
home = [
  config.flake.modules.homeManager.home-darwin
  config.flake.modules.homeManager.home-my-tool
];
```

### Homebrew Formulae & Casks

`nix-homebrew` manages Homebrew declaratively.

- **Shared across all Macs**: add packages to `flake-modules/darwin/common/homebrew.nix` in `homebrew.casks` or `homebrew.brews`.
- **Host-specific**: add them directly in `hosts/macbook/default.nix`:

```nix
{...}: {
  # ... existing networking config ...

  homebrew = {
    casks = [
      "raycast"
      "visual-studio-code"
    ];
    brews = [
      "ffmpeg"
    ];
  };
}
```

> **Homebrew cleanup behavior:** `flake-modules/darwin/common/homebrew.nix` sets `homebrew.onActivation.cleanup = "none"`. This ensures existing GUI apps or manually installed Homebrew packages are not uninstalled when switching configurations.

---

## 7. Troubleshooting

| Problem | Cause | Solution |
|---------|-------|----------|
| `/etc/zshrc` or `/etc/bashrc` error during switch | Existing default macOS shell config files not managed by `nix-darwin` | Back them up: `sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin` and `sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin`, then re-run switch |
| `SOPS_AGE_KEY_FILE` error / decryption fails | `~/.config/sops/age/keys.txt` is missing or `.sops.yaml` was not updated with the Mac's key | Follow Step 3: verify `keys.txt` exists and has `0600` permissions. Ensure `sops updatekeys secrets/secrets.yaml` was run and committed on an authorized machine |
| Cannot find decrypted secret in `/run/secrets/` | On macOS with Home Manager, secrets are written to the user directory, not system-wide `/run/secrets/` | Check `~/.config/sops-nix/secrets/<SECRET_NAME>`. SSH keys are placed directly into `~/.ssh/` |
| `error: getting status of ...: No such file or directory` or new module ignored | Untracked file in git repository | Run `git add <new-file>` so the Nix flake evaluator includes it |
| x86 Homebrew package fails to build/run on Apple Silicon | Rosetta 2 is not installed | Run `softwareupdate --install-rosetta --agree-to-license` |
| Manually installed apps or Homebrew packages removed | `cleanup = "zap"` or `"uninstall"` configured | Ensure `homebrew.onActivation.cleanup = "none"` in `flake-modules/darwin/common/homebrew.nix` |
| Touch ID for `sudo` stops working after a major macOS update | Apple updates occasionally overwrite `/etc/pam.d/sudo` | Run `mise run darwin-switch` to reapply `security.pam.services.sudo_local.touchIdAuth = true` |
