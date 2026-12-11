{
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ../../system/extra.nix
    ./hardware-configuration.nix
  ];

  # Bootloader EFI rápido
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
      timeout = 1;
      efi.canTouchEfiVariables = true;
    };

    kernelParams = [ "amd_pstate=active" ];

    kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
    };
  };

  # Evita espera de rede no boot
  systemd.services.NetworkManager-wait-online.enable = false;

  # Hardware AMD, Energia e Gráficos (VA-API / Vulkan)
  services.power-profiles-daemon.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Otimização de NVMe
  fileSystems."/".options = [ "noatime" ];
  services.fstrim.enable = true;

  # Compressão de RAM com baixa latência (lz4) + proteção OOM
  zramSwap = {
    enable = true;
    algorithm = "lz4";
    memoryPercent = 50;
  };

  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
    freeSwapThreshold = 10;
  };

  # Rede e Localização
  networking = {
    hostName = "nixtrix";
    networkmanager.enable = true;
  };

  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "pt_BR.UTF-8";

  # Usuário e Permissões de Sessão
  security.polkit.enable = true;
  users.users.parrvx = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  # Limpeza de sistema, logs e Nix Store
  environment.defaultPackages = lib.mkForce [ ];
  documentation = {
    enable = false;
    nixos.enable = false;
    man.enable = false;
    info.enable = false;
  };

  services.journald.settings.Journal = {
    SystemMaxUse = "100M";
    MaxRetentionSec = "7day";
  };

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
    optimise.automatic = true;
  };

  system.stateVersion = "26.05";
}
