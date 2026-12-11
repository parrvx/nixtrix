{ pkgs, myPkgs, ... }:
{
  imports = [
    ../home/wm/river/system.nix
    ./pentest.nix
    ./fpv.nix
    ./autologin.nix
  ];

  # Áudio leve com baixa latência
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Ambientes de projeto automáticos
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Gerenciador Nix + Garbage Collection automática (mantém últimas 3 gerações > 4 dias)
  programs.nh = {
    enable = true;
    flake = "/home/parrvx/nixtrix";
    clean = {
      enable = true;
      extraArgs = "--keep-since 4d --keep 3";
    };
  };

  environment.systemPackages = with pkgs; [
    libnotify
    yazi
  ];
}
