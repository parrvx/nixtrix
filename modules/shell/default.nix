{ pkgs }:
let
  shellInit = pkgs.runCommand "devshell-init.sh" { } ''
    ${pkgs.zoxide}/bin/zoxide init bash > $out
    ${pkgs.carapace}/bin/carapace _carapace bash >> $out
    ${pkgs.skim}/bin/sk --shell bash --shell-bindings >> $out
  '';
in
pkgs.mkShell {
  packages = with pkgs; [
    nixfmt
    curl
    yazi
    gitui
    delta
    skim
    carapace
    zoxide
  ];

  shellHook = ''
    export EDITOR="hx"
    export VISUAL="hx"

    alias l="ls -la"
    alias lg="gitui"
    alias fzf="sk"
    alias ..="cd .."
    alias ...="cd ../.."
    alias rb="nh os switch && nh home switch"
    alias nfmt="cd ~/nixtrix && nix fmt && nix flake check && git add ."
    alias z="zoxide"

    function y() {
      local tmp cwd
      tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
      command yazi "$@" --cwd-file="$tmp"
      IFS= read -r -d "" cwd < "$tmp"
      [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
      command rm -f -- "$tmp"
    }

    source ${shellInit}
    echo "Ambiente de desenvolvimento Nix carregado!"
  '';
}
