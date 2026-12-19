{
  flake.modules.homeManager.multimedia = { pkgs, ... }: {
    home.packages = with pkgs; [
      vlc
      gimp      # retouche d'image
      feishin   # lecteur pour Navidrome
    ];
  };
}
