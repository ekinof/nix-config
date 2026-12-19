{
  flake.modules.homeManager.multimedia = { pkgs, ... }: {
    home.packages = [ pkgs.vlc ];
  };
}
