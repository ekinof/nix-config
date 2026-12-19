{
  flake.modules.nixos.terminal = {
    programs.zsh.enable = true;
  };
  flake.modules.homeManager.terminal = {
    programs.zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      setOptions = [ "INTERACTIVE_COMMENTS" ];   # autorise les # commentaires au clavier
    };
    programs.starship.enable = true;
    programs.ghostty = {
      enable = true;
      settings.font-family = "JetBrainsMono Nerd Font";
    };
  };
}
