{
  flake.modules.homeManager.communication = { pkgs, ... }: {
    home.packages = with pkgs; [
        discord              # client officiel
        protonmail-desktop   # Proton Mail
    ];
  };
}
