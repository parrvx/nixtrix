{ pkgs }:
{
  myhelix = pkgs.callPackage ./helix.nix { };
  mytmux = pkgs.callPackage ./tmux.nix { };
}
