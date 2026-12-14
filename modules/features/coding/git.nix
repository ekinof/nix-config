{
  flake.modules.homeManager.git = {
    programs.git = {
      enable = true;
      settings = {
        user.name = "ekinof";
        user.email = "contact@ekinof.com";
        init.defaultBranch = "main";
        pull.rebase = true;
      };
    };
    programs.gh = {
      enable = true;
      settings.git_protocol = "ssh";   # clé SSH servie par Proton Pass
    };
  };
}
