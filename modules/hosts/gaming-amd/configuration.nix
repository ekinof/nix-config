{ config, ... }:
{
  flake.modules.nixos.gaming-amdConfiguration = { pkgs, ... }: {
    imports = [ config.flake.modules.nixos.gaming-amdHardware ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.systemd-boot.configurationLimit = 5;
    boot.loader.efi.canTouchEfiVariables = true;

    # noyau récent : meilleur support de la RX 9070 XT (RDNA 4)
    boot.kernelPackages = pkgs.linuxPackages_latest;

    networking.hostName = "gaming-amd";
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

    # --- matériel : Ryzen 7 9800X3D + Radeon RX 9070 XT ---
    hardware.cpu.amd.updateMicrocode = true;
    hardware.graphics = {
      enable = true;
      enable32Bit = true;          # Vulkan 32 bits pour Steam/Proton
    };
    hardware.amdgpu.initrd.enable = true;   # pilote GPU chargé dès le démarrage
    services.lact.enable = true;            # réglage du GPU (fréquences, ventilateurs)

    # Bluetooth et périphériques Logitech (récepteur Bolt, Solaar)
    hardware.bluetooth.enable = true;
    hardware.logitech.wireless = {
      enable = true;
      enableGraphical = true;
    };

    services.openssh.enable = true;
    security.rtkit.enable = true;
    services.pipewire = { enable = true; pulse.enable = true; };
    services.power-profiles-daemon.enable = true;
    services.printing.enable = true;
    programs.git.enable = true;
    environment.systemPackages = with pkgs; [ wget curl vim cups-pk-helper ];

    # version de NixOS installée sur CE PC : ne plus la changer ensuite
    system.stateVersion = "26.11";
  };
}
