{ pkgs }:
let
  shellEnv = pkgs.callPackage ./shell-env.nix { };
in
{
  inherit shellEnv;
  myhelix = pkgs.callPackage ./helix.nix { };
  mytmux = pkgs.callPackage ./tmux.nix { inherit shellEnv; };
}
