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

        # Disable the standard CSI and SS3 arrow key sequences in every ZLE map.
        for keymap in emacs viins vicmd; do
          for key in $'\e[A' $'\e[B' $'\e[C' $'\e[D' \
                     $'\eOA' $'\eOB' $'\eOC' $'\eOD'; do
            bindkey -M "$keymap" -r "$key" 2>/dev/null
          done
        done
      ''
    ];

    shellAliases = {
      ll = "ls -l";
      edit = "sudo -e";
      update-laptop = "sudo nixos-rebuild switch --flake /home/ramo/nixos-dotfiles#laptop";
      update-desktop = "sudo nixos-rebuild switch --flake /home/ramo/nixos-dotfiles#desktop";
      sync-nixos = "cd /home/ramo/nixos-dotfiles && git pull";
      restart-doom-daemon = "emacsclient -e '(kill-emacs)' && emacs --daemon";
      btw = "echo I use nixos btw";
    };

    history = {
      size = 10000;
      path = "${config.home.homeDirectory}/.zsh_history";
      ignoreAllDups = true;
    };
  };
}
