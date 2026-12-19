{ inputs, ... }: {
  flake.modules.homeManager.storage = { pkgs, ... }: {
    home.packages = [
      inputs.proton-drive-sync.packages.${pkgs.stdenv.hostPlatform.system}.proton-drive-sync
    ];
  };
}
