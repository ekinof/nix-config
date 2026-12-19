{ inputs, ... }: {
  flake.modules.homeManager.internet = { pkgs, ... }: {
    # navigateur principal
    programs.firefox = {
      enable = true;
      # thème officiel Catppuccin Mocha Mauve, installé depuis addons.mozilla.org
      policies.ExtensionSettings."{76aabc99-c1a8-4c1e-832b-d4f2941d5a7a}" = {
        installation_mode = "force_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/catppuccin-mocha-mauve-git/latest.xpi";
      };
      profiles.default = {
        id = 0;
        isDefault = true;   # aussi thémé Catppuccin par theme.nix
        settings."extensions.activeThemeID" = "{76aabc99-c1a8-4c1e-832b-d4f2941d5a7a}";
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
