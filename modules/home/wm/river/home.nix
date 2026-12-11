{ ... }:
{
  imports = [
    ./river.nix
    ./fuzzel.nix
    ./wlr.nix
    ./mako.nix
    ./foot.nix
  ];

  programs.bottom = {
    enable = true;
    settings = {
      flags = {
        battery = true;
        # Opcional: atualiza a cada 1.5s em vez de 1s para reduzir uso de CPU do monitor
        rate = 1500;
      };
    };
  };
}
