{
  flake.modules.nixos.irc = { pkgs, config, lib, ... }:
    let
      domainName = "macks.cloud";
      sslCertDir = config.security.acme.certs.${domainName}.directory;
    in
    {
      users.users.soju = {
        isSystemUser = true;
        group = "soju";
        extraGroups = [ "nginx" ];
      };
      users.groups.soju = { };
      systemd.services.soju.serviceConfig = {
        User = "soju";
        Group = "soju";
        DynamicUser = lib.mkForce false;
      };
      security.acme.certs = {
        "${domainName}" = {
          postRun = "systemctl reload soju.service";
        };
      };
      services.soju = {
        enable = true;
        listen = [ ":6698" ];
        hostName = "bouncer.macks.cloud";
        tlsCertificate = "${sslCertDir}/cert.pem";
        tlsCertificateKey = "${sslCertDir}/key.pem";
      };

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
          network.name = "irc.macks.cloud";
          server = {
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
      services.thelounge = {
        enable = true;
        extraConfig = {
          reverseProxy = true;
          host = "127.0.0.1";
          port = 6699;
          defaults = {
            name = "irc.macks.cloud";
            host = "irc.macks.cloud";
            port = 6697;
            nick = "user%%%";
            join = "#chat";
          };
        };
      };
      users.users.nginx.extraGroups = [ "thelounge" ];
      services.nginx.virtualHosts."irc.macks.cloud" = {
        forceSSL = true;
        useACMEHost = "macks.cloud";
        locations."/".proxyPass = "http://127.0.0.1:6699";
      };
      networking.firewall.allowedTCPPorts = [ 6697 6698 ];
    };
}
