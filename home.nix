{ config, lib, pkgs, inputs, ... }:

{
  home.username = "ramo";
  home.homeDirectory = "/home/ramo";
  home.stateVersion = "26.05";

  # Create symlinks between nixos-dotfiles and the normal paths, and keep
  # Rime's Jyutping schemas and dictionaries pinned to the Flake inputs.
  home.file =
    let
      yamlFiles = source: lib.filterAttrs
        (name: kind: kind == "regular" && lib.hasSuffix ".yaml" name)
        (builtins.readDir source);
      rimeFiles = source:
      lib.mapAttrs'
        (name: _: lib.nameValuePair ".config/ibus/rime/${name}" {
          source = "${source}/${name}";
        })
        (yamlFiles source);
    in
    {
      ".config/vim".source = ./config/vim;
      ".config/doom".source = ./config/doom;
      ".local/bin".source = ./local/bin;
      ".config/htop".source = ./config/htop;

      # Autostartup applications
      # IBus started with its Wayland frontend instead.
      ".config/autostart/ibus-daemon.desktop".text = ''
        [Desktop Entry]
          Name=IBus Wayland
          Type=Application
          Exec=ibus start --type=wayland
      '';

      # Doom Emacs daemon startup
      ".config/autostart/doom-emacs-daemon.desktop".text = ''
        [Desktop Entry]
          Name=Doom Emacs Daemon
          Type=Application
          Exec=${config.home.homeDirectory}/.config/emacs/bin/doom run --daemon
      '';
        
    }
    // (rimeFiles inputs.rime-cantonese)
    // (rimeFiles inputs.rime-loengfan)
    // {
      ".config/ibus/rime/default.custom.yaml".text = ''
        patch:
            schema_list:
              - schema: jyut6ping3
      '';
    };

  home.sessionPath = [
    "$HOME/.config/emacs/bin"
    "$HOME/.local/bin"
  ];

  imports = [
    ./imports/zsh.nix
    ./imports/python.nix
    inputs.nix-doom-emacs-unstraightened.homeModule
  ];

  programs.alacritty = {
    enable = true;
    settings.window.opacity = 0.88;
  };

  # Open the Doom Emacs desktop launcher in COSMIC Terminal and attach to the
  # daemon started at login.
  xdg.desktopEntries.doom-emacs = {
    name = "Doom Emacs";
    comment = "Doom Emacs in a terminal";
    exec = "cosmic-term -e emacsclient -t";
    terminal = false;
    type = "Application";
    categories = [ "Utility" "TextEditor" ];
  };

  programs.doom-emacs = {
    enable = true;
    doomDir = ./config/doom;
    doomLocalDir = "${config.xdg.dataHome}/nix-doom";
    # `:os tty` needs kkp; make it explicit in Unstraightened's Nix package set.
    extraPackages = epkgs: [ epkgs.kkp ];
    # Keep emacs binary available for services.emacs and emacsclient
    provideEmacs = true;
  };

  home.packages = (with pkgs; [
    # --- Doom Emacs Core & Search Tools ---
    ripgrep                   # Fast text searching (used by Doom Vertico/Consult)
    fd                        # Fast file finding (recommended for Doom Projectile/Vertico)
    # emacs
    gcc                       # Compiler for Tree-Sitter & Emacs native compilation
    nodejs                    # Runtime required by npm-based language servers
    pandoc                    # Markdown compiler used by Doom's markdown-preview
    glslang                   # GLSL validator used by Doom's cc module
    pipenv                    # Python environment manager used by Doom's python module
    symbola                   # Fallback font for glyphs not covered by active fonts

    # --- Language Servers (LSP) & Formatters for Doom Emacs ---
    pyright                   # Python LSP -> provides pyright-langserver (for: (python +pyright))
    clang-tools               # C/C++ LSP -> provides clangd (for: (cc +lsp))
    nil                       # Nix LSP -> provides nil (for: (nix +lsp))
    nixpkgs-fmt               # Nix code formatter
    bash-language-server      # Shell script LSP -> provides bash-language-server (for: sh)
    haskell-language-server   # Haskell LSP -> provides haskell-language-server-wrapper (for: (haskell +lsp))
    texlab                    # LaTeX LSP -> provides texlab (for: latex)
    lua-language-server       # Lua LSP -> provides lua-language-server (for: lua)
    yaml-language-server      # YAML LSP -> provides yaml-language-server (for: yaml)
    vscode-langservers-extracted # JSON LSP -> provides vscode-json-language-server (for: json)
    xclip                     # Doom tty yank from system clipboard

    # --- Dependencies for vterm in Doom Emacs ---
    cmake
    gnumake
    libtool

    # --- Applications ---
    # google-chrome
    spotify

    texliveFull # Latex all included

    # Linux sandbox helper used by Codex CLI.
    bubblewrap
  ]) ++ [
    # OpenAI Codex CLI from the separately updated codex-cli-nix input.
    inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
    
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Aaro Karhu";
        email = "aaro.karhu19@gmail.com";
      };
      init.defaultBranch = "main";
    }; 
  };
}
