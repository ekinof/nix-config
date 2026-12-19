{
  flake.modules.nixos.gaming = { pkgs, ... }: {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];   # Proton-GE en plus de Proton
    };
    programs.gamemode.enable = true;
  };

  flake.modules.homeManager.gaming = { pkgs, ... }: {
    # GOG Galaxy n'existe pas sous Linux : Heroic gère GOG, Epic et Amazon
    home.packages = [ pkgs.heroic ];
  };
}
