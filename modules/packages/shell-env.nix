{
  pkgs,
  lib ? pkgs.lib,
  ...
}:
let
  cliPackages = with pkgs; [
    skim
    fd
    bat
    ripgrep
    zoxide
    carapace
    yazi
    gitui
    delta
    gawk
  ];

  cliBinPath = lib.makeBinPath cliPackages;

  initScript = pkgs.writeText "nixtrix-shell-init.sh" ''
    export PATH="${cliBinPath}:$PATH"
    export EDITOR="hx"
    export VISUAL="hx"

    # Matrix theme (#13f507) & previews for Skim (sk)
    export SKIM_DEFAULT_OPTIONS=" \
      --height 45% --layout=reverse --border rounded \
      --color=bg+:#1c1b22,bg:#000000,spinner:#13f507,hl:#13f507 \
      --color=fg:#ffffff,header:#13f507,info:#13f507,pointer:#13f507 \
      --color=marker:#13f507,fg+:#ffffff,prompt:#13f507,hl+:#13f507"

    export SKIM_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
    export SKIM_CTRL_T_COMMAND="$SKIM_DEFAULT_COMMAND"
    export SKIM_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :300 {} 2>/dev/null || cat {}'"

    export SKIM_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"
    export SKIM_ALT_C_OPTS="--preview 'ls -la --color=always {}'"

    export SKIM_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:hidden:wrap --bind '?:toggle-preview'"

    # Tool integrations
    eval "$(${pkgs.zoxide}/bin/zoxide init bash)"
    eval "$(${pkgs.carapace}/bin/carapace _carapace bash)"
    eval "$(${pkgs.skim}/bin/sk --shell bash --shell-bindings)"

    # Aliases & Yazi wrapper
    alias l="ls -la --color=auto"
    alias lg="gitui"
    alias fzf="sk"
    alias z="zoxide"
    alias ..="cd .."
    alias ...="cd ../.."
    alias rb="nh os switch -H nixtrix && nh home switch -c parrvx@nixtrix"
    alias nfmt="cd ~/nixtrix && nix fmt && nix flake check && git add ."

    function y() {
      local tmp cwd
      tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
      command yazi "$@" --cwd-file="$tmp"
      IFS= read -r -d "" cwd < "$tmp"
      [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
      command rm -f -- "$tmp"
    }
  '';
in
{
  packages = cliPackages;
  binPath = cliBinPath;
  inherit initScript;
}
