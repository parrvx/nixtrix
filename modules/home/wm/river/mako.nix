{ ... }: {
  services.mako = {
    enable = true;

    settings = {
      default-timeout = 5000;
      border-radius = 7;
      border-size = 2;
      padding = "15";
      margin = "20";
      border-color = "#13f507";
      text-color = "#13f507";
      background-color = "#000000";
      anchor = "top-right";
      font = "JetBrainsMono Nerd Font 11";
    };
  };
}
