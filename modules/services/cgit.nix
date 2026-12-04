{
  flake.modules.nixos.cgit = { pkgs, ... }: {
    services.cgit = {
      "git.macks.cloud" = {
        enable = true;
        scanPath = "/data/git/public";
        package = pkgs.cgit;
        gitHttpBackend.checkExportOkFiles = false;
        settings = {
          section-from-path = 1;
          root-title = "git.macks.cloud";
          root-desc = "welcome to some of my small projects";
          readme = ":README.md";
          about-filter = "${pkgs.cgit}/lib/cgit/filters/about-formatting.sh";
          source-filter = "${pkgs.cgit}/lib/cgit/filters/syntax-highlighting.py";
          enable-git-config = true;
          enable-index-owner = false;
        };
      };
    };
    services.nginx.virtualHosts."git.macks.cloud".forceSSL = true;
    services.nginx.virtualHosts."git.macks.cloud".useACMEHost = "macks.cloud";

    # enable git here to allow setting a global config for safe directories
    programs.git.enable = true;
    programs.git.config.safe.directory = "/data/git/*";

    users = {
      users.git = {
        isSystemUser = true;
        group = "git";
        home = "/data/git";
        createHome = true;
        shell = "${pkgs.git}/bin/git-shell";
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICOZx2ejqskuEDw9ZagBJ/srl0kZHki5VwYa2oxM/+Yi max"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ96dj94d7joqGSLX4NPiFFk9rsXrw4lUlP5LnyU5ZZT max@work"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJo4e5imxuwQG3GPvW3GcArKupqn8+jOyY5XIVqPc/af max@phone"
        ];
      };
      groups.git = { };
    };
  };
}
