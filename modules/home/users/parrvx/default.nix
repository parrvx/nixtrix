{ ... }:
{
  imports = [
    ../../wm/river/home.nix
    ../../../shell/bash.nix
    ./git.nix
    ./packages.nix
  ];

  home = {
    username = "parrvx";
    homeDirectory = "/home/parrvx";
    stateVersion = "26.05";
  };
}
