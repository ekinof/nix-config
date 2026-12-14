{
  flake.modules.nixos.docker = {
    virtualisation.docker.enable = true;
    users.users.ekinof.extraGroups = [ "docker" ];
  };
}
