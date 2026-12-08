{ pkgs, ... }:

{
  # Shared desktop and user setup for both machines.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Hong_Kong";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "fi";

  services.xserver = {
    enable = true;
    xkb.layout = "fi";
  };
  services.displayManager.cosmic-greeter.enable = true;
  services.displayManager.defaultSession = "cosmic";
  services.desktopManager.cosmic.enable = true;

  programs.zsh.enable = true;
  programs.firefox.enable = true;
  programs.steam.enable = true;
  programs.nix-ld.enable = true;

  services.upower.enable = true;

  users.users.ramo = {
    isNormalUser = true;
    shell = pkgs.zsh;
    packages = [ pkgs.tree ];
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    alacritty
    zip
    unzip
    acpi
    htop
    fd
    tlp
    direnv
    wl-clipboard
    cosmic-ext-applet-minimon
    cosmic-ext-applet-external-monitor-brightness
    discord
    markdown
    nixfmt
    glsl
    shellcheck
  ];

  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
}
