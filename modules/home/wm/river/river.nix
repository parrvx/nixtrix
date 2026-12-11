{
  config,
  pkgs,
  ...
}:
let
  # Script de senhas via Fuzzel com PATH isolado
  passageMenu = pkgs.writeShellScriptBin "passage-menu" ''
    export PASSAGE_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt"
    export PASSAGE_DIR="$HOME/.passage"

    export PATH="${
      pkgs.lib.makeBinPath [
        pkgs.passage
        pkgs.fuzzel
        pkgs.wl-clipboard
        pkgs.libnotify
        pkgs.findutils
        pkgs.gnused
      ]
    }:$PATH"

    SECRET=$(find "$PASSAGE_DIR" -type f -name "*.age" | sed "s|^$PASSAGE_DIR/||; s|\.age$||" | fuzzel --dmenu -p "  Passage: ")
    if [ -n "$SECRET" ]; then
      passage -c "$SECRET"
      notify-send "Passage" "Password for '$SECRET' copied to clipboard!"
    fi
  '';

  # Gera dinamicamente os atalhos das tags 1..9 + tag 0 (todas)
  tagBindings =
    builtins.concatLists (
      builtins.genList (
        i:
        let
          n = toString (i + 1);
          mask = toString (builtins.foldl' (acc: _: acc * 2) 1 (builtins.genList (x: x) i));
        in
        [
          "Super ${n} set-focused-tags ${mask}"
          "Super+Shift ${n} set-view-tags ${mask}"
          "Super+Control ${n} toggle-focused-tags ${mask}"
          "Super+Shift+Control ${n} toggle-view-tags ${mask}"
        ]
      ) 9
    )
    ++ [
      "Super 0 set-focused-tags 4294967295"
      "Super+Shift 0 set-view-tags 4294967295"
    ];
in
{
  wayland.windowManager.river = {
    enable = true;

    # Garante que o systemd --user receba o ambiente Wayland uma única vez na sessão
    systemd.variables = [
      "WAYLAND_DISPLAY"
      "XDG_CURRENT_DESKTOP"
    ];

    extraSessionVariables = {
      "KIND_EXPERIMENTAL_PROVIDER" = "podman";
      "QT_WAYLAND_DISABLE_WINDOWDECORATION" = "1";
      "MOZ_ENABLE_WAYLAND" = "1";
      "_JAVA_AWT_WM_NONREPARENTING" = "1";
    };

    settings = {
      # Comportamento & Aparência
      attach-mode = "bottom";
      focus-follows-cursor = "disabled";
      hide-cursor = {
        when-typing = "enabled";
        timeout = 5000;
      };
      keyboard-layout = "br";
      set-repeat = "50 300";

      background-color = "0x000000";
      border-color-focused = "0x18f005";
      border-color-unfocused = "0x000000";

      default-layout = "rivertile";

      # Touchpad
      input."pointer-1267-228-Elan_Touchpad" = {
        tap = "enabled";
      };

      # Regras de janela
      rule-add = {
        "-app-id" = {
          "'float*'" = {
            "-title" = {
              "'foo'" = "float";
            };
          };
          "'bar'" = "csd";
        };
      };

      # Modo Passthrough (útil para VMs no virt-manager ou sessões remotas)
      declare-mode = [ "passthrough" ];

      # Atalhos de mouse
      map-pointer.normal = {
        "Super BTN_LEFT" = "move-view";
        "Super BTN_RIGHT" = "resize-view";
        "Super BTN_MIDDLE" = "toggle-float";
      };

      # Atalhos principais (mescla automaticamente com wlr.nix por ser uma lista)
      map = {
        normal = [
          # Aplicativos e utilitários (usa footclient em vez de foot para economizar RAM)
          "Super X spawn fuzzel"
          "Super W spawn firefox"
          "Super+Shift Return spawn footclient"
          "Super+Shift P spawn '${passageMenu}/bin/passage-menu'"
          "Super+Shift S spawn 'grim -g \"$(slurp)\" - | wl-copy'"
          "Super+Shift R spawn '~/.config/river/init'"

          # Áudio
          "Super+Alt = spawn 'pulsemixer --change-volume +5'"
          "Super+Alt - spawn 'pulsemixer --change-volume -5'"
          "Super+Alt 0 spawn 'pulsemixer --toggle-mute'"

          # Gerenciamento de janelas e foco
          "Super C close"
          "Super Return zoom"
          "Super Space toggle-float"
          "Super F toggle-fullscreen"
          "Super F11 enter-mode passthrough"

          "Super J focus-view next"
          "Super K focus-view previous"
          "Super+Shift J swap next"
          "Super+Shift K swap previous"

          # Monitores
          "Super Period focus-output next"
          "Super Comma focus-output previous"
          "Super+Shift Period send-to-output next"
          "Super+Shift Comma send-to-output previous"

          # Layout rivertile
          "Super H send-layout-cmd rivertile 'main-ratio -0.05'"
          "Super L send-layout-cmd rivertile 'main-ratio +0.05'"
          "Super+Shift H send-layout-cmd rivertile 'main-count +1'"
          "Super+Shift L send-layout-cmd rivertile 'main-count -1'"
          "Super Up send-layout-cmd rivertile 'main-location top'"
          "Super Right send-layout-cmd rivertile 'main-location right'"
          "Super Down send-layout-cmd rivertile 'main-location bottom'"
          "Super Left send-layout-cmd rivertile 'main-location left'"

          # Janelas flutuantes (mover, encaixar e redimensionar)
          "Super+Alt H move left 100"
          "Super+Alt J move down 100"
          "Super+Alt K move up 100"
          "Super+Alt L move right 100"
          "Super+Alt+Control H snap left"
          "Super+Alt+Control J snap down"
          "Super+Alt+Control K snap up"
          "Super+Alt+Control L snap right"
          "Super+Alt+Shift H resize horizontal -100"
          "Super+Alt+Shift J resize vertical 100"
          "Super+Alt+Shift K resize vertical -100"
          "Super+Alt+Shift L resize horizontal 100"
        ]
        ++ tagBindings;

        passthrough = [
          "Super F11 enter-mode normal"
        ];
      };
    };

    # Apenas lógica imperativa que precisa de controle de processo/loop no init
    # Apenas lógica imperativa que precisa de controle de processo/loop no init
    extraConfig = ''
      # Teclas de mídia e brilho (ativas tanto destravado quanto bloqueado)
      for mode in normal locked; do
        riverctl map $mode None XF86Eject spawn 'eject -T'
        riverctl map $mode None XF86AudioMedia spawn 'playerctl play-pause'
        riverctl map $mode None XF86AudioPlay  spawn 'playerctl play-pause'
        riverctl map $mode None XF86AudioPrev  spawn 'playerctl previous'
        riverctl map $mode None XF86AudioNext  spawn 'playerctl next'
        riverctl map $mode None XF86MonBrightnessUp   spawn 'brightnessctl set +5%'
        riverctl map $mode None XF86MonBrightnessDown spawn 'brightnessctl set 5%-'
      done

      # Reinicia o wallpaper com segurança ao recarregar o River (Super+Shift+R)
      pkill -x swaybg || true
      swaybg -i ${../../../../assets/wallpaper.png} -m fill &

      # Reinicia o rivertile com segurança ao recarregar o River (Super+Shift+R)
      pkill -x rivertile || true
      rivertile -view-padding 0 -outer-padding 0 &
    '';
  };

  # Remove decorações redundantes do GTK3 no Wayland
  xdg.configFile."gtk-3.0/gtk.css".text = ''
    headerbar.default-decoration {
      margin-bottom: 50px;
      margin-top: -100px;
    }
    window.csd,
    window.csd decoration {
      box-shadow: none;
    }
  '';
}
