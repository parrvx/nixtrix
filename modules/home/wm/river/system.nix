# /home/parrvx/nixtrix/modules/home/wm/river/system.nix
{ pkgs, lib, ... }:
{
  programs.river-classic = {
    enable = true;
  };

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      dejavu_fonts
      noto-fonts
      noto-fonts-color-emoji
    ];

    fontconfig = {
      enable = lib.mkForce true; # Sobrescreve o 'false' do installation-cd-minimal.nix
      defaultFonts = {
        monospace = [
          "JetBrainsMono Nerd Font"
          "DejaVu Sans Mono"
        ];
        sansSerif = [
          "Noto Sans"
          "DejaVu Sans"
        ];
        serif = [
          "Noto Serif"
          "DejaVu Serif"
        ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  environment.systemPackages = with pkgs; [
    pulsemixer
    brightnessctl
    playerctl
    grim
    slurp
    wl-clipboard
    swaybg
    fontconfig
  ];
}
