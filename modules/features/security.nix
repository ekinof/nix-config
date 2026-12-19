{
  flake.modules.nixos.security = {
    services.gnome.gnome-keyring.enable = true;
  };
  flake.modules.homeManager.security = { pkgs, ... }: {
    home.packages = [ pkgs.proton-pass pkgs.proton-pass-cli ];
    home.sessionVariables = {
      SSH_AUTH_SOCK = "$HOME/.ssh/proton-pass-agent.sock";
      # Contournement de https://github.com/NixOS/nixpkgs/issues/497155
      PROTON_PASS_KEY_PROVIDER = "fs";
    };
    systemd.user.sessionVariables.PROTON_PASS_KEY_PROVIDER = "fs";
    systemd.user.services.proton-pass-ssh-agent = {
      Unit = { Description = "Proton Pass SSH agent"; After = [ "default.target" ]; };
      Service = {
        ExecStart = "${pkgs.proton-pass-cli}/bin/pass-cli ssh-agent start --vault-name Personal";
        Restart = "on-failure";
        RestartSec = "5s";
      };
      Install.WantedBy = [ "default.target" ];
    };
  };
}
