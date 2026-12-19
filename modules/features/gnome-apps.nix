{
  flake.modules.nixos.gnome-apps = {
    services.gvfs.enable = true;
    # Sans l'indexeur Tracker, Nautilus attend ~4,5 s au premier lancement
    services.gnome.tinysparql.enable = true;
    services.gnome.localsearch.enable = true;
    programs.appimage = { enable = true; binfmt = true; };
  };
  flake.modules.homeManager.gnome-apps = { pkgs, ... }: {
    home.packages = with pkgs; [
      nautilus file-roller gnome-calculator gnome-disk-utility
      gnome-text-editor loupe evince mission-center
    ];
  };
}
