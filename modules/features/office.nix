{
  flake.modules.homeManager.office = { pkgs, ... }: {
    home.packages = [ pkgs.obsidian ];
  };
}
