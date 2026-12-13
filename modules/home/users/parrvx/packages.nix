{
  pkgs,
  lib,
  myPkgs,
  ...
}:
{
  home.packages =
    (lib.filter lib.isDerivation (builtins.attrValues myPkgs))
    ++ (with pkgs; [
      iamb
      firefox
      zathura
      anki
      weechat
    ]);
}
