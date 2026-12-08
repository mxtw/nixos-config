{
  flake.modules.nixos.gamja = { pkgs, ... }:
    let
      domain = "macks.cloud";
      gamja-config = pkgs.writeText "config.json" (builtins.toJSON {
        server = {
          url = "wss://irc.${domain}/webirc";
          autojoin = "#chat";
          ping = 30;
        };
      });
    in
    {
      services.nginx.virtualHosts = {
        "irc.${domain}" = {
          forceSSL = true;
          useACMEHost = domain;
          locations."/".root = "${pkgs.gamja}";
          locations."/webirc" = {
            proxyWebsockets = true;
            proxyPass = "http://127.0.0.1:6699";
          };
          locations."= /config.json".alias = gamja-config;
        };
      };
      services.ergochat.settings.server = {
        websockets.allowed-origins = [ "https://irc.${domain}" ];
        listeners."127.0.0.1:6699".websocket = true;
      };
    };
}
