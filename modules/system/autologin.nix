{ lib, ... }:
{
  # lib.mkForce sobrescreve o autologin "nixos" da Live ISO pelo seu usuário
  services.getty.autologinUser = lib.mkForce "parrvx";

  # Inicia o River automaticamente apenas ao logar no tty1 (mantém tty2..tty6 livres como fallback)
  programs.bash.loginShellInit = ''
    if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
      exec river
    fi
  '';
}
