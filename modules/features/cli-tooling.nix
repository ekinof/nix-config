{
  flake.modules.homeManager.cli-tooling = { pkgs, ... }: {
    home.packages = with pkgs; [
      fastfetch fd fzf jq nixfmt ripgrep scrcpy unzip glow uv vim wget
    ];
    programs.bat.enable = true;   # thème Catppuccin appliqué par theme.nix
    programs.zoxide = { enable = true; enableZshIntegration = true; };
    programs.yazi = { enable = true; enableZshIntegration = true; };
  };
}
