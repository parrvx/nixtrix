# /home/parrvx/nixtrix/modules/hosts/live/configuration.nix
{
  pkgs,
  lib,
  modulesPath,
  inputs,
  myPkgs,
  ...
}:
{
  imports = [
    # Base oficial de Live ISO do NixOS
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
    # Integra o Home Manager direto na imagem da ISO
    inputs.home-manager.nixosModules.home-manager
    # Seus módulos de sistema (River, Pipewire, Autologin, etc.)
    ../../system/extra.nix
  ];

  # Evita problemas com specialisations na geração da ISO
  specialisation = lib.mkForce { };

  # Desativa documentação mínima do installer se desejar economizar espaço
  documentation.enable = lib.mkForce false;

  # Configuração do usuário e Home Manager embutido
  users.users.parrvx = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
    ];
    initialPassword = "nixtrix"; # Senha padrão para sudo
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs myPkgs; };
    users.parrvx = import ../../home/users/parrvx;
  };

  # Ajustes de hardware genéricos para rodar em qualquer PC via USB
  networking = {
    hostName = "nixtrix-live";
    networkmanager.enable = true;
    wireless.enable = lib.mkForce false; # Evita conflito com NetworkManager
  };

  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "pt_BR.UTF-8";

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Em Live USB, zram ajuda muito já que / roda em RAM (tmpfs)
  zramSwap = {
    enable = true;
    algorithm = "lz4";
    memoryPercent = 50;
  };

  # Copia o código-fonte do seu flake para dentro da ISO em /home/parrvx/nix
  # (útil para usar os devShells pentest, rust, python ou atalhos do River)
  system.activationScripts.copyFlake = ''
    mkdir -p /home/parrvx/nixtrix
    cp -rn ${inputs.self}/* /home/parrvx/nixtrix/
    chown -R parrvx:users /home/parrvx/nixtrix
    chmod -R u+w /home/parrvx/nixtrix
  '';
  # Opcional: pré-carrega os devShells na Nix Store da ISO para funcionarem offline!
  system.extraDependencies = [
    inputs.self.devShells.x86_64-linux.default.inputDerivation
    inputs.self.devShells.x86_64-linux.pentest.inputDerivation
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  system.stateVersion = "26.05";
}
