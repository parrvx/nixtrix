{
  pkgs,
  lib,
  config,
  myPkgs,
  ...
}:
let
  footclient = "${pkgs.foot}/bin/footclient";
  mytmux = lib.getExe myPkgs.mytmux;

  toggleTor = pkgs.writeShellScript "toggle-tor" ''
    if systemctl is-active --quiet tor.service; then
      systemctl stop tor.service
      ${pkgs.libnotify}/bin/notify-send -u low "Tor Proxy" "Daemon parado (127.0.0.1:9050 offline)"
    else
      systemctl start tor.service
      ${pkgs.libnotify}/bin/notify-send -u normal "Tor Proxy" "Daemon iniciado (127.0.0.1:9050 ativo)"
    fi
  '';

  mkMenu =
    name: menu:
    let
      configFile = pkgs.writeText "wlr-which-key-${name}.yaml" (
        lib.generators.toYAML { } {
          anchor = "center";
          background = "#000000";
          color = "#13f507";
          border = "#13f507";
          separator = " - ";
          border_width = 2;
          corner_r = 15;
          padding = 15;
          rows_per_column = 5;
          inherit menu;
        }
      );
    in
    "${lib.getExe pkgs.wlr-which-key} ${configFile}";
in
{
  wayland.windowManager.river.settings.map.normal = [
    (
      "Super D spawn '"
      + mkMenu "apps" [
        {
          key = "t";
          desc = "Terminal (tmux)";
          cmd = "${footclient} -e ${mytmux} new-session -A -s main";
        }
        {
          key = "m";
          desc = "Matrix (Iamb)";
          cmd = "${footclient} -e iamb";
        }
      ]
      + "'"
    )
    (
      "Super S spawn '"
      + mkMenu "system" [
        {
          key = "d";
          desc = "Shutdown";
          cmd = "systemctl poweroff";
        }
        {
          key = "r";
          desc = "Reboot";
          cmd = "systemctl reboot";
        }
        {
          key = "s";
          desc = "Suspend";
          cmd = "systemctl suspend";
        }
        {
          key = "h";
          desc = "Hibernate";
          cmd = "systemctl hibernate";
        }
        {
          key = "t";
          desc = "Bottom";
          cmd = "${footclient} -e btm";
        }
        {
          key = "v";
          desc = "Volume";
          cmd = "${footclient} -e pulsemixer";
        }
        {
          key = "x";
          desc = "Toggle Tor";
          cmd = "${toggleTor}";
        }
      ]
      + "'"
    )
    (
      "Super M spawn '"
      + mkMenu "modes" [
        {
          key = "t";
          desc = "Terminal Mode";
          cmd = "bash ${config.home.homeDirectory}/nixtrix/assets/scripts/terminal.sh";
        }
      ]
      + "'"
    )
    (
      "Super G spawn '"
      + mkMenu "games" [
        {
          key = "f";
          desc = "Factorio";
          cmd = "lutris lutris:rungameid/4";
        }
      ]
      + "'"
    )
    (
      "Super N spawn '"
      + mkMenu "nix" [
        {
          key = "t";
          desc = "Test";
          cmd = "${footclient} -e nix flake check ${config.home.homeDirectory}/nixtrix";
        }
        {
          key = "r";
          desc = "Rebuild";
          cmd = "${footclient} -e bash -c 'nh os switch ${config.home.homeDirectory}/nixtrix -H nixtrix && nh home switch ${config.home.homeDirectory}/nixtrix -c parrvx@nixtrix'";
        }
        {
          key = "c";
          desc = "Clean";
          cmd = "${footclient} -e bash -c 'rm -rf ${config.home.homeDirectory}/.local/share/Trash/files/* ${config.home.homeDirectory}/.local/share/Trash/info/* && nh clean all'";
        }
      ]
      + "'"
    )
  ];
}
