{ inputs, ... }: {
  flake.modules.homeManager.internet = { pkgs, ... }: {
    home.packages = [
      inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
