{ inputs, config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in {
  flake.nixosConfigurations.nixvm = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [
      # socle de la machine
      nixos.nixvmConfiguration

      # features système
      nixos.desktop
      nixos.ide
      nixos.docker
      nixos.gaming
      nixos.gnome-apps
      nixos.security
      nixos.terminal
      nixos.theme

      inputs.home-manager.nixosModules.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.ekinof = {
          imports = [
            hm.ekinof
            hm.ai
            hm.internet
            hm.cli-tooling
            hm.communication
            hm.desktop
            hm.gaming
            hm.git
            hm.gnome-apps
            hm.multimedia
            hm.office
            hm.security
            hm.storage
            hm.terminal
            hm.theme
          ];
        };
      }
    ];
  };
}
