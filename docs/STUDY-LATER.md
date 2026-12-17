# Study later: project Python environments on NixOS

When there is time, learn how these pieces fit together and decide whether to
keep this project's current setup or move it to a flake. No migration is needed
right now.

## Topics to revisit

- **`shell.nix` versus a flake `devShell`:** both define a development shell.
  This project uses `shell.nix` and `.envrc` with `use nix`. A flake puts the
  shell under `devShells` and can pin Nix inputs in `flake.lock`.
- **direnv:** it activates a directory's environment; it does not install the
  Python packages. `.envrc` authorization, Zsh integration, and Doom's
  `envrc-global-mode` are separate things.
- **Python packages:** keep project dependencies in the project environment,
  declared in `pyproject.toml` and locked with `uv.lock`, instead of relying on
  Home Manager's global `python3.withPackages` set.
- **NixOS native libraries and CUDA:** keep host-specific runtime needs in the
  Nix shell. This project needs `/run/opengl-driver/lib` in `LD_LIBRARY_PATH`
  so pip-installed PyTorch can find the active NVIDIA driver.
- **Emacs:** learn how the buffer's direnv environment reaches `M-x compile`,
  and reload it with `M-x envrc-reload` after shell changes.

## Small experiment for later

Make a disposable Python project with a flake `devShell`, an `.envrc` using
`use flake`, and a `pyproject.toml` managed by uv. Check that:

1. `direnv exec . python -c 'import sys; print(sys.executable)'` uses that
   project's `.venv`.
2. Entering the directory activates the same environment in Zsh and Doom.
3. Doom's compilation command can import the declared project dependency.
4. Nix native libraries and, if using CUDA, the host driver are visible to the
   Python process.

Keep the current working `shell.nix` as a reference until the experiment works.

## Starting points

- NixOS development environments: <https://wiki.nixos.org/wiki/Development_environment_with_nix-shell>
- direnv's Nix helpers (`use nix` and `use flake`): <https://github.com/direnv/direnv/blob/master/man/direnv-stdlib.1.md>
- uv project environments and lockfiles: <https://docs.astral.sh/uv/guides/projects/>
- NixOS CUDA setup: <https://wiki.nixos.org/wiki/CUDA>

## Current setup to remember

- `~/machine-learning/learning/.envrc`: `use nix`.
- `~/machine-learning/learning/shell.nix`: Python virtualenv, native libraries,
  and the NVIDIA driver library path.
- `~/nixos-dotfiles/config/doom/init.el` enables Doom's direnv module;
  `config.el` enables `envrc-global-mode`.
- The Zsh Home Manager direnv hook was identified as a separate missing setup
  item; check whether it has been added before expecting automatic activation
  in a regular terminal.
