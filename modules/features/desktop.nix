{
  flake.modules.nixos.desktop = { pkgs, ... }: {
    programs.niri.enable = true;
    programs.dux-shell = {
      enable = true;
      systemd.enable = true;
    };
    services.displayManager.gdm.enable = true;
    environment.systemPackages = [ pkgs.xwayland-satellite ];
    fonts.packages = with pkgs; [ noto-fonts noto-fonts-color-emoji nerd-fonts.jetbrains-mono ];
  };

  flake.modules.homeManager.desktop = { config, ... }: {
    # ~/.config/niri -> ~/nix-config/assets/niri (lien modifiable, hors du store)
    xdg.configFile."niri".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/nix-config/assets/niri";

    home.file."Pictures/Wallpapers".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/nix-config/assets/wallpapers";
  };
}
