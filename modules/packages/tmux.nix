{
  pkgs,
  shellEnv,
  ...
}:
let
  tmuxBashRc = pkgs.writeText "tmux-bashrc" ''
    [ -f /etc/bashrc ] && source /etc/bashrc
    [ -f ~/.bashrc ] && source ~/.bashrc
    source ${shellEnv.initScript}
  '';

  tmuxSessionizer = pkgs.writeShellScriptBin "tmux-sk-switch" ''
    TARGET=$(tmux list-windows -a -F "#{session_name}:#{window_index} - #{window_name} (#{pane_current_path})" \
      | sk --reverse --border rounded --prompt="  Tmux Switch: " \
      | awk '{print $1}')
    if [ -n "$TARGET" ]; then
      tmux switch-client -t "$TARGET"
    fi
  '';

  tmuxConf = pkgs.writeText "tmux.conf" ''
    set -g default-shell ${pkgs.bashInteractive}/bin/bash
    set -g default-command "${pkgs.bashInteractive}/bin/bash --rcfile ${tmuxBashRc} -i"
    set -g default-terminal "xterm-256color"
    set -ga terminal-overrides ",xterm-256color:Tc"

    set-environment -g PATH "${shellEnv.binPath}:/run/current-system/sw/bin:/etc/profiles/per-user/$USER/bin"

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

    # Vi-style copy mode integrated with Wayland clipboard
    bind -T copy-mode-vi v send-keys -X begin-selection
    bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "wl-copy"
  '';

  tmuxWithConfig = pkgs.symlinkJoin {
    name = "tmux-configured";
    paths = [ pkgs.tmux ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/tmux \
        --add-flags "-f ${tmuxConf}" \
        --prefix PATH : ${shellEnv.binPath}
    '';
  };
in
tmuxWithConfig.overrideAttrs (oa: {
  meta = (oa.meta or { }) // {
    description = "Customized Tmux terminal multiplexer with Skim integration";
    mainProgram = "tmux";
  };
})
