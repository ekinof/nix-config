{ inputs, ... }: {
  flake.modules.homeManager.ai = { pkgs, ... }: {
    home.packages = with pkgs; [
      claude-code        # CLI Claude Code
      opencode           # CLI opencode
      opencode-desktop   # appli opencode
      t3code             # T3 Code
    ] ++ [
      # Claude Desktop : bêta Linux officielle reconditionnée en flake
      inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-fhs
    ];
  };
}
