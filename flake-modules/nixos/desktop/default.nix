{
  config,
  lib,
  ...
}: {
  flake.modules.nixos.desktop = {pkgs, ...}: {
    imports = with config.flake.modules.nixos; [
      desktop-dux
      desktop-hyprland
      desktop-fonts
      desktop-steam
      desktop-virt-manager
      desktop-rclone
      desktop-samba-mount
      desktop-lazy
      # desktop-proton
      desktop-localsend
    ];

    # dconf D-Bus service is required for gsettings changes to propagate through
    # xdg-desktop-portal to apps like Chromium (prefers-color-scheme).
    programs.dconf.enable = true;

    # Install Proton Pass extension system-wide for Google Chrome / Chromium via managed policies
    # (/etc/opt/chrome/policies/managed/ and /etc/chromium/policies/managed/)
    programs.chromium = {
      enable = true;
      extensions = ["ghmbeldphafepmbegfdlkpapadhbakde"];
    };

    # udisks2 provides the daemon that udiskie talks to for mounting removable media.
    services.udisks2.enable = true;

    # GVfs provides virtual filesystem support, trash, and volume management.
    services.gvfs.enable = true;

    # UPower daemon for monitoring power and battery level.
    services.upower.enable = true;

    # GNOME Keyring provides the freedesktop Secret Service that spotifast
    # (and other apps) use to remember sign-in credentials.
    services.gnome.gnome-keyring.enable = true;

    # Start and unlock the keyring at login through greetd (dux-greeter).
    security.pam.services.greetd.enableGnomeKeyring = true;

    # Allow mDNS (UDP 5353) so Spotify Connect / Soloist devices are
    # discoverable on the local network. Without this the firewall drops
    # incoming multicast, which hides Soloist from the Spotify app.
    networking.firewall.allowedUDPPorts = [5353];

    services.fwupd = {
      enable = true;
      extraRemotes = [];
    };

    # fwupd-refresh.service periodically checks for firmware updates from LVFS.
    # Skip the embargo remote (pre-release firmware under NDA).
    systemd.services.fwupd-refresh.serviceConfig.ExecStart =
      lib.mkForce "${pkgs.fwupd}/bin/fwupdmgr refresh --ignore-embargo";

    systemd.timers.fwupd-refresh.enable = false;

    # Enable sound with pipewire.
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = false;
    };
  };
}
