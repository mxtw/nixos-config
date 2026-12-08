{
  flake.modules.nixos.ergo = { pkgs, config, lib, ... }:
    let
      domainName = "macks.cloud";
      sslCertDir = config.security.acme.certs.${domainName}.directory;
    in
    {
      users.users.ergo = {
        isSystemUser = true;
        group = "ergo";
        extraGroups = [ "nginx" ];
      };
      users.groups.ergo = { };
      systemd.services.ergochat.serviceConfig = {
        User = "ergo";
        Group = "ergo";
        DynamicUser = lib.mkForce false;
      };
      services.ergochat = {
        enable = true;
        settings = {
          network.name = "macks.cloud";
          server = {
            enforce-utf8 = true;
            name = "irc.macks.cloud";
            motd = pkgs.writeText "ergo.motd" ''
              welcome to irc.macks.cloud!
            '';
            ip-cloaking = {
              enabled = true;
              netname = "irc.macks.cloud";
            };
            listeners = {
              ":6697" = {
                tls = {
                  cert = "${sslCertDir}/cert.pem";
                  key = "${sslCertDir}/key.pem";
                };
              };
            };
          };
        };
      };
      networking.firewall.allowedTCPPorts = [ 6697 ];
    };
}
