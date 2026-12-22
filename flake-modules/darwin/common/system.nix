{ ... }: {
  flake.modules.darwin.common-system = { ... }: {
    # Touch ID authentication for sudo (persists across macOS updates)
    security.pam.services.sudo_local.touchIdAuth = true;

    # Enable zsh shell environment integration
    programs.zsh.enable = true;

    # Sensible macOS defaults
    system.defaults = {
      dock = {
        autohide = true;
        mru-spaces = false;
      };
      finder = {
        AppleShowAllExtensions = true;
        FXPreferredViewStyle = "Nlsv"; # List view
        _FXShowPosixPathInTitle = true;
      };
      NSGlobalDomain = {
        AppleShowAllExtensions = true;
        InitialKeyRepeat = 15;
        KeyRepeat = 2;
      };
    };
  };
}
