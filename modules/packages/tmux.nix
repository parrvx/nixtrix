# Tmux configuration managed using Nix
{
  pkgs,
  lib ? pkgs.lib,
  ...
}:
let
  # Shared binary path for all tools used inside Tmux sessions and popups
  tmuxToolsPath = lib.makeBinPath (
    with pkgs;
    [
      skim
      fd
      bat
      ripgrep
      zoxide
      wl-clipboard-rs
      gawk
    ]
  );

  # Pre-generate shell integration scripts (completion + Ctrl-T/Ctrl-R/Alt-C bindings) in the Nix Store
  skimInit = pkgs.runCommand "skim-bash-init.sh" { } ''
    ${pkgs.skim}/bin/sk --shell bash --shell-bindings > $out
  '';

  zoxideInit = pkgs.runCommand "zoxide-bash-init.sh" { } ''
    ${pkgs.zoxide}/bin/zoxide init bash > $out
  '';

  # 1. Custom Bash initialization script exclusively for sessions inside mytmux
  tmuxBashRc = pkgs.writeText "tmux-bashrc" ''
    # Source system and user bashrc files if they exist
    [ -f /etc/bashrc ] && source /etc/bashrc
    [ -f ~/.bashrc ] && source ~/.bashrc

    # Prepend wrapper tools AFTER sourcing bashrc files so PATH is never overwritten
    export PATH="${tmuxToolsPath}:$PATH"

    # Matrix theme (#13f507) and rich previews for Skim (sk)
    export SKIM_DEFAULT_OPTIONS=" \
      --height 45% --layout=reverse --border rounded \
      --color=bg+:#1c1b22,bg:#000000,spinner:#13f507,hl:#13f507 \
      --color=fg:#ffffff,header:#13f507,info:#13f507,pointer:#13f507 \
      --color=marker:#13f507,fg+:#ffffff,prompt:#13f507,hl+:#13f507"

    # File search (Ctrl+T) using fd + preview with bat
    export SKIM_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
    export SKIM_CTRL_T_COMMAND="$SKIM_DEFAULT_COMMAND"
    export SKIM_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :300 {} 2>/dev/null || cat {}'"

    # Directory search (Alt+C) using fd + directory listing preview
    export SKIM_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"
    export SKIM_ALT_C_OPTS="--preview 'ls -la --color=always {}'"

    # History search (Ctrl+R)
    export SKIM_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:hidden:wrap --bind '?:toggle-preview'"

    # Load pre-compiled skim keybindings and zoxide initialization
    source ${skimInit}
    source ${zoxideInit}

    # Compatibility alias for scripts/muscle memory calling fzf
    alias fzf="sk"

    # Everyday aliases
    alias l="ls -la --color=auto"
    alias ..="cd .."
    alias ...="cd ../.."
  '';

  # 2. Skim session/window switcher script inside Tmux (Prefix + f)
  tmuxSessionizer = pkgs.writeShellScriptBin "tmux-sk-switch" ''
    TARGET=$(tmux list-windows -a -F "#{session_name}:#{window_index} - #{window_name} (#{pane_current_path})" \
      | sk --reverse --border rounded --prompt="  Tmux Switch: " \
      | awk '{print $1}')
    if [ -n "$TARGET" ]; then
      tmux switch-client -t "$TARGET"
    fi
  '';

  # 3. Tmux configuration generated in the Nix Store
  tmuxConf = pkgs.writeText "tmux.conf" ''
    set -g default-shell ${pkgs.bashInteractive}/bin/bash
    set -g default-command "${pkgs.bashInteractive}/bin/bash --rcfile ${tmuxBashRc} -i"
    set -g default-terminal "xterm-256color"
    set -ga terminal-overrides ",xterm-256color:Tc"

    # Ensure Tmux server and popup commands inherit the wrapped tool paths
    set-environment -g PATH "${tmuxToolsPath}:/run/current-system/sw/bin:/etc/profiles/per-user/$USER/bin"

    # Matrix visual theme (#13f507)
    set -g status-position top
    set -g status-style "bg=#000000,fg=#13f507"
    set -g status-left " #[bold]#[fg=#13f507] #S  "
    set -g status-right "#[fg=#ffffff]%H:%M #[fg=#13f507] "
    set -g window-status-format " #I:#W "
    set -g window-status-style "fg=#555555"
    set -g window-status-current-format " #[bold]#I:#W* "
    set -g window-status-current-style "bg=#13f507,fg=#000000"
    set -g pane-border-style "fg=#1c1b22"
    set -g pane-active-border-style "fg=#13f507"

    # Usability & RAM efficiency
    set -g mouse on
    set -g mode-keys vi
    set -g base-index 1
    setw -g pane-base-index 1
    set -g renumber-windows on
    set -g history-limit 5000
    set -s escape-time 0
    set -g clock-mode-style 24

    # Intuitive splits preserving the current working directory
    bind | split-window -h -c "#{pane_current_path}"
    bind - split-window -v -c "#{pane_current_path}"
    bind c new-window -c "#{pane_current_path}"

    # Vim-style pane navigation (Prefix + h/j/k/l)
    bind h select-pane -L
    bind j select-pane -D
    bind k select-pane -U
    bind l select-pane -R

    # Quick session/window switcher with Skim (Prefix + f)
    bind f display-popup -E -w 70% -h 50% "${tmuxSessionizer}/bin/tmux-sk-switch"

    # Vi-style copy mode integrated with Wayland clipboard (wl-copy from wl-clipboard-rs)
    bind -T copy-mode-vi v send-keys -X begin-selection
    bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "wl-copy"
  '';

  # 4. Wrapper injecting tmux.conf and tools into PATH
  tmuxWithConfig = pkgs.symlinkJoin {
    name = "tmux-configured";
    paths = [ pkgs.tmux ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/tmux \
        --add-flags "-f ${tmuxConf}" \
        --prefix PATH : ${tmuxToolsPath}
    '';
  };
in
tmuxWithConfig.overrideAttrs (oa: {
  meta = (oa.meta or { }) // {
    description = "Customized Tmux terminal multiplexer with Skim integration";
    mainProgram = "tmux";
  };
})
