# This is being imported at system level through modules/system/extra.nix
{ pkgs, ... }:
{
  programs.river-classic = {
    enable = true;
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    dejavu_fonts
  ];

  environment.systemPackages = with pkgs; [
    pulsemixer
    brightnessctl
    playerctl
    grim
    slurp
    wl-clipboard
    swaybg
  ];
}
