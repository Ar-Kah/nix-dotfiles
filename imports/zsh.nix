{ config, pkgs, lib, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
      theme = ""; 
    };

    # Use initContent instead of initExtraFirst / initExtra
    initContent = lib.mkMerge [
      (lib.mkBefore ''
        if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
          source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
        fi
      '')
      ''
        # Source Powerlevel10k theme
        source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme

        # Source user p10k config directly from your dotfiles
        source ${./p10k.zsh}

        # Disable arrow keys in the zsh shell
        bindkey "${terminfo[kcuu1]}" undefined-key # Up arrow
        bindkey "${terminfo[kcud1]}" undefined-key # Down arrow
        bindkey "${terminfo[kcub1]}" undefined-key # Left arrow
        bindkey "${terminfo[kcuf1]}" undefined-key # Right arrow

      ''
    ];

    shellAliases = {
      ll = "ls -l";
      edit = "sudo -e";
      update-laptop = "sudo nixos-rebuild switch --flake /home/ramo/nixos-dotfiles#laptop";
      update-desktop = "sudo nixos-rebuild switch --flake /home/ramo/nixos-dotfiles#desktop";
      sync-nixos = "cd /home/ramo/nixos-dotfiles && git pull";
      btw = "echo I use nixos btw";
    };

    history = {
      size = 10000;
      path = "${config.home.homeDirectory}/.zsh_history";
      ignoreAllDups = true;
    };
  };
}
