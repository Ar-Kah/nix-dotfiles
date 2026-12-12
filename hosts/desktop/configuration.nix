{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../imports/common.nix
    ../../imports/printer.nix
    ../../imports/input-method.nix
  ];

  networking.hostName = "nixos-desktop";

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  programs.steam = {
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  programs.gamescope.enable = true;

  programs.nix-ld = {
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
    ];
  };

  services.nordvpn.enable = true;
  users.groups.i2c = { };
  services.udev.extraRules = ''
    KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"
  '';
  users.users.ramo.extraGroups = [ "wheel" "adbusers" "nordvpn" "i2c" ];

  # Android-tools is used for graphineos flashing
  # environment.systemPackages = with pkgs; [ android-tools ];

  system.stateVersion = "26.05";
}
