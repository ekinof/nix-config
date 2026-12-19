{ config, ... }:
{
  flake.modules.nixos.nixvmConfiguration = { pkgs, ... }: {
    imports = [ config.flake.modules.nixos.nixvmHardware ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.systemd-boot.configurationLimit = 5;
    boot.loader.efi.canTouchEfiVariables = true;

    networking.hostName = "nixvm";
    networking.networkmanager.enable = true;

    time.timeZone = "Europe/Paris";
    i18n.defaultLocale = "fr_FR.UTF-8";
    # Logitech MX Mechanical Mini Mac (QWERTY ISO, touche §) :
    # disposition US Macintosh, accents façon macOS avec ⌥ droit
    services.xserver.xkb = {
      layout = "us";
      variant = "mac";
    };
    console.useXkbConfig = true;   # même disposition en console

    services.displayManager.defaultSession = "niri";

    users.users.ekinof = {
      isNormalUser = true;
      extraGroups = [ "wheel" "networkmanager" "input" ];
      shell = pkgs.zsh;
    };

    nixpkgs.config.allowUnfree = true;
    nix.settings = {
      experimental-features = [ "nix-command" "flakes" ];
      trusted-users = [ "root" "ekinof" ];
      auto-optimise-store = true;
    };
    nix.gc.automatic = true;
    nix.gc.options = "--delete-older-than 7d";

    virtualisation.vmware.guest.enable = true;
    services.openssh.enable = true;
    security.rtkit.enable = true;
    services.pipewire = { enable = true; pulse.enable = true; };
    services.power-profiles-daemon.enable = true;
    services.printing.enable = true;
    programs.git.enable = true;
    environment.systemPackages = with pkgs; [ wget curl vim cups-pk-helper ];

    system.stateVersion = "26.11";
  };
}
