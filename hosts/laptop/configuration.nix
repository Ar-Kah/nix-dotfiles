{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../imports/common.nix
    ../../imports/printer.nix
    ../../imports/input-method.nix
  ];

  networking.hostName = "nixos-laptop";

  boot.kernelParams = [ "acpi_backlight=native" ];
  services.system76-scheduler.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  users.users.ramo.extraGroups = [ "wheel" "nordvpn" ];
  services.nordvpn.enable = true;

  environment.systemPackages = with pkgs; [
    lua
    luarocks
  ];

  system.stateVersion = "26.05";
}
