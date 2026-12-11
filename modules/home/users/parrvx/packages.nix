{ pkgs, myPkgs, ... }:
{
  home.packages =
    (builtins.attrValues myPkgs)
    ++ (with pkgs; [
      iamb
      firefox
      zathura
      anki
      weechat
    ]);
}
