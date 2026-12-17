# Python, direnv, Doom Emacs, and CUDA troubleshooting

This note records the environment and training failures encountered while
running `~/machine-learning/learning/diffusion.py` from Doom Emacs on NixOS.
It is intended as a repeatable diagnosis guide for this setup.

## Environment layout

The project environment is assembled in three layers:

1. `~/machine-learning/learning/.envrc` contains `use nix`.
2. `~/machine-learning/learning/shell.nix` provides Python and shared libraries,
   adds runtime library paths in `shellHook`, creates `.venv` if needed, then
   activates it.
3. Doom's `:tools (direnv +envrc)` module and `envrc-global-mode` apply direnv
   variables to visited file buffers. Compilation launched from such a buffer
   can then use the project Python and libraries.

These layers solve different problems. Allowing `.envrc` authorizes its
contents; it does not install a Zsh hook. The Zsh hook handles automatic
activation in interactive terminals. Doom's `envrc` package handles buffers
inside Emacs. `direnv exec . COMMAND` evaluates the environment for one command
without relying on either shell's hook.

## Problems and fixes

### 1. `direnv allow` was mistaken for automatic shell integration

**Symptom:** From the project directory, plain `python` resolved to
`/etc/profiles/per-user/ramo/bin/python`; `VIRTUAL_ENV` and `LD_LIBRARY_PATH`
were unset. That interpreter could not import the Torch package installed in
the project's `.venv`.

**Cause:** `direnv status` showed that the project `.envrc` was allowed, but the
Home Manager Zsh configuration in `imports/zsh.nix` did not initialize direnv's
Zsh hook. The system package list installed `direnv`, but installing the
executable alone does not add the hook to Zsh startup.

**Diagnosis:** This command succeeded and printed the `.venv` interpreter,
virtualenv path, and Torch version:

```sh
direnv exec . python -c 'import os, sys, torch; print(sys.executable); print(os.getenv("VIRTUAL_ENV")); print(torch.__version__)'
```

That isolated the issue to automatic activation, not the `.envrc` contents or
Torch installation. Later, Emacs compilation output included `direnv: success`
and listed `VIRTUAL_ENV` and `LD_LIBRARY_PATH`; that confirmed Doom's buffer
environment was active even though the interactive Zsh hook was absent.

**Home Manager fix for interactive Zsh:** Add this to `home.nix` (or an
appropriate Home Manager module):

```nix
programs.direnv = {
  enable = true;
  enableZshIntegration = true;
  nix-direnv.enable = true;
};
```

This configuration was identified but was not applied to `~/nixos-dotfiles`
during the debugging session. After applying it through the usual configuration
activation, start a new Zsh session and enter the project directory. For a
one-off command, `direnv exec . ...` remains a useful independent check.

**Emacs reload:** After changing `shell.nix`, focus the project's Python source
buffer and run `M-x envrc-reload`, then rerun `M-x compile`. A running shell or
vterm process keeps its original environment; restart that process to load the
new variables.

### 2. The Nix shell does not install the Python packages

The project's `shell.nix` declares Python and native libraries, and creates a
virtualenv. It does not declare or install `torch`, `torchvision`, or `deepinv`.
Those packages were present in the existing `.venv`, but a newly created
virtualenv will not automatically contain them.

Keep Python dependencies in a project dependency file (for example,
`requirements.txt` or a `pyproject.toml`) and install from that file when
creating the environment, or declare compatible packages in Nix. This makes a
fresh environment reproducible and avoids relying on the contents of a mutable
`.venv` left over from an earlier setup.

### 3. PyTorch initially could not load `libstdc++.so.6`

**Symptom:** Importing Torch outside the Nix shell failed with:

```text
OSError: libstdc++.so.6: cannot open shared object file: No such file or directory
```

**Cause:** The pip-installed Torch wheel needs native shared libraries. The
project's shell provides `stdenv.cc.cc.lib`, `zlib`, and `libGL`, and puts their
library directories in `LD_LIBRARY_PATH`. Running the project Python without
the direnv/Nix environment omits that path.

**Rule:** Run the project through direnv or from an Emacs buffer with envrc
active. Do not use the global/profile Python to diagnose packages installed in
`.venv`.

### 4. CUDA driver was active, but PyTorch could not find it from the Nix shell

**Symptom:** PyTorch raised `Found no NVIDIA driver on your system` when the
script moved the model to CUDA. At the same time, `nvidia-smi` successfully
reported a GeForce GTX 1660 and NVIDIA driver 620.73.04.

**Cause:** `nvidia-smi` confirmed that the host driver was loaded, but the
project's `LD_LIBRARY_PATH` did not include the NixOS driver library directory.
CUDA programs need to load the host's `libcuda.so.1`; on NixOS the active
graphics driver libraries are exposed under `/run/opengl-driver/lib`.

**Fix made:** The project's `shell.nix` now prefixes that directory to
`LD_LIBRARY_PATH`, before the Nix store library directories:

```nix
export LD_LIBRARY_PATH="/run/opengl-driver/lib:${pkgs.lib.makeLibraryPath [
  pkgs.stdenv.cc.cc.lib
  pkgs.zlib
  pkgs.libGL
]}:$LD_LIBRARY_PATH"
```

The fix was confirmed by the user: the CUDA check worked after reloading direnv.
If this error returns, first verify `nvidia-smi` on the host, then inspect the
Nix-shell value of `LD_LIBRARY_PATH` and confirm it includes
`/run/opengl-driver/lib`.

## Repeatable checks

### Check the project shell outside Emacs

From the project directory:

```sh
direnv status
direnv exec . python -c 'import os, sys; print(sys.executable); print(os.getenv("VIRTUAL_ENV")); print(os.getenv("LD_LIBRARY_PATH"))'
direnv exec . python -c 'import torch; print(torch.__version__); print(torch.cuda.is_available()); print(torch.cuda.get_device_name(0) if torch.cuda.is_available() else "CUDA unavailable")'
```

Expected: Python resolves to `~/machine-learning/learning/.venv/bin/python`,
`VIRTUAL_ENV` points to `.venv`, `LD_LIBRARY_PATH` includes
`/run/opengl-driver/lib`, Torch imports, and CUDA reports the GPU.

### Check compilation in Doom

1. Visit `diffusion.py` from the project directory.
2. If `shell.nix` changed since the buffer loaded, run `M-x envrc-reload`.
3. Run `M-x compile` with `python3 diffusion.py`.
4. If imports fail, temporarily compile this probe before importing Torch:

   ```sh
   python3 -c 'import os, sys; print(sys.executable); print(os.getenv("VIRTUAL_ENV")); print(os.getenv("LD_LIBRARY_PATH")); import torch; print(torch.__version__); print(torch.cuda.is_available())'
   ```

Printing the interpreter and environment before importing Torch preserves the
diagnostic output even when the import fails.

## Configuration references

- `~/machine-learning/learning/.envrc`
- `~/machine-learning/learning/shell.nix`
- `~/machine-learning/learning/diffusion.py`
- `config/doom/init.el` enables `(direnv +envrc)`.
- `config/doom/config.el` enables `envrc-global-mode`.
- `imports/zsh.nix` configures Zsh; at the time of investigation it did not
  configure the direnv hook.
- `home.nix` is the shared Home Manager configuration for laptop and desktop.

## Diagnostic caveat

An earlier command run inside the assistant's restricted execution sandbox could
not connect to `/nix/var/nix/daemon-socket/socket`. That was a sandbox access
failure, not evidence that the user's Nix daemon or direnv setup was broken.
Prefer commands run in the user's actual terminal or Emacs session when checking
host GPU and Nix daemon behavior.
