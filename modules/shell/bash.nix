{ myPkgs, ... }:
{
  home.packages = myPkgs.shellEnv.packages;

  programs.bash = {
    enable = true;
    enableCompletion = true;

    # Histórico otimizado para uso com Skim (Ctrl+R)
    historyControl = [
      "ignoredups"
      "erasedups"
    ];
    historySize = 10000;
    historyFileSize = 20000;

    # Carrega variáveis, keybindings (skim/zoxide/carapace), aliases e função y()
    initExtra = ''
      source ${myPkgs.shellEnv.initScript}
    '';
  };
}
