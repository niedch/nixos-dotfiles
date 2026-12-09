# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  boot.loader.grub.enable = false;
  boot.loader.generic-extlinux-compatible.enable = true;

  # Pin to the 6.12 LTS kernel. The 6.18.x series has a known ethernet
  # regression on Raspberry Pi (lan78xx/smsc95xx/bcmgenet drivers) that
  # leaves the Pi bootable but with no network. Revisit once upstream
  # confirms the fix is in a newer stable release.
  boot.kernelPackages = pkgs.linuxPackages_6_12;

  networking.hostName = "rpi2";
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.powersave = false;
  networking.extraHosts = ''
    127.0.0.1 rpi2
    ::1 rpi2
  '';

  environment.systemPackages = with pkgs; [
    iw
  ];

  time.timeZone = "Europe/Vienna";

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    require-sigs = false;
  };
  system.stateVersion = "26.05";
}

