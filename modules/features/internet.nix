{ inputs, ... }: {
  flake.modules.homeManager.internet = { pkgs, ... }: {
    # navigateur principal
    programs.firefox = {
      enable = true;
      profiles.default = {
        id = 0;
        isDefault = true;   # aussi thémé Catppuccin par theme.nix
        # Catppuccin règle des extensions : Nix devient seul maître de leurs réglages
        extensions.force = true;
      };
    };

    # Firefox ouvre les liens et les pages web
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "text/html" = "firefox.desktop";
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
        "x-scheme-handler/about" = "firefox.desktop";
        "x-scheme-handler/unknown" = "firefox.desktop";
      };
    };

    home.packages = [
      inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs.deluge   # client BitTorrent
      pkgs.proton-vpn
    ];
  };
}
