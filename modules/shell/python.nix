{ pkgs }:
let
  baseShell = import ./default.nix { inherit pkgs; };
in
baseShell.overrideAttrs (old: {
  packages =
    (old.packages or [ ])
    ++ (with pkgs; [
      typst
      pyright # Carregado sob demanda apenas neste ambiente
      (python3.withPackages (
        ps: with ps; [
          polars
          duckdb
        ]
      ))
    ]);

  shellHook = ''
    ${old.shellHook}
    echo "-> Complemento Python, Pyright & Typst ativo!"
  '';
})
