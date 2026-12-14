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
}
