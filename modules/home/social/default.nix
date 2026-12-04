{
  flake.modules.homeManager.social = { pkgs, ... }:
    let
      catgirl-custom = pkgs.catgirl.overrideAttrs
        (finalAttrs: previousAttrs: {
          patches = (previousAttrs.patches or [ ]) ++ [ ./patches/catgirl/0001-Add-history-command.patch ];
        });
    in
    {
      home.packages = with pkgs;
        [
          chatterino2
          streamlink
          teamspeak6-client
          profanity
          catgirl-custom
        ];

      programs.vesktop = {
        enable = true;
        vencord.useSystem = true;
      };
    };
}
