{
  flake.modules.nixos.ide = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      vscode
      jetbrains-toolbox
      phpstorm
    ];
    # aide les IDE téléchargés par Toolbox à démarrer sur NixOS
    programs.nix-ld.enable = true;
  };
}
