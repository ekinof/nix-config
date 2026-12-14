{
  flake.modules.nixos.terminal = {
    programs.zsh.enable = true;
  };
  flake.modules.homeManager.terminal = {
    programs.zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
    };
    programs.starship.enable = true;
    programs.ghostty = {
      enable = true;
      settings.font-family = "JetBrainsMono Nerd Font";
    };
  };
}
