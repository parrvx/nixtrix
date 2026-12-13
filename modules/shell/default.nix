{ pkgs }:
let
  shellEnv = pkgs.callPackage ../packages/shell-env.nix { };
in
pkgs.mkShell {
  packages =
    shellEnv.packages
    ++ (with pkgs; [
      nixfmt
      curl
    ]);

  shellHook = ''
    source ${shellEnv.initScript}
    echo "Nix development environment loaded!"
  '';
}
