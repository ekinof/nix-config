{ inputs, ... }:
let
  ctp = {
    enable = true;
    autoEnable = true;
    flavor = "mocha";   # latte, frappe, macchiato ou mocha
    accent = "mauve";
  };
in {
  flake.modules.nixos.theme = {
    imports = [ inputs.catppuccin.nixosModules.catppuccin ];
    catppuccin = ctp;   # console TTY
  };
  flake.modules.homeManager.theme = {
    imports = [ inputs.catppuccin.homeModules.catppuccin ];
    # Ghostty, Starship, bat, yazi, zsh-syntax-highlighting
    catppuccin = ctp // {
      cursors.enable = true;
      gtk.icon.enable = true;
      firefox.enable = false;
    };
    home.pointerCursor.enable = true;
    xdg.configFile."dms/custom-themes/catppuccin.json".source =
      "${inputs.catppuccin-dms}/catppuccin.json";
  };
}
