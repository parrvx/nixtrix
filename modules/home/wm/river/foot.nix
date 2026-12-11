{ ... }:
{
  programs.foot = {
    enable = true;
    server.enable = true; # Inicia 'foot --server' via systemd --user

    settings = {
      main = {
        term = "xterm-256color";
        font = "JetBrainsMono Nerd Font:size=11";
      };

      colors-dark = {
        background = "000000";
        foreground = "ffffff";
      };
    };
  };
}
