{ config, lib, pkgs, ... }:

{
  home.packages = [
    (pkgs.writeShellScriptBin "nosetests" ''
      exec ${pkgs.python3Packages.nose2}/bin/nose2 "$@"
    '')
    (pkgs.python3.withPackages (ps: with ps; [
      numpy
      pillow
      matplotlib
      jupyter
      pytest
      pyopengl
      glfw
      jupyterlab
      nbclient
      nbformat
      scikit-learn
      scikit-image
    ]))
  ];
}
