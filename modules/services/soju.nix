{
  flake.modules.nixos.soju = { config, lib, ... }:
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
      networking.firewall.allowedTCPPorts = [ 6698 ];
    };
}
