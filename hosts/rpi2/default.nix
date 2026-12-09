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

