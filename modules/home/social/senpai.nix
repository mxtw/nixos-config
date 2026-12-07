{
  flake.modules.homeManager.senpai = { config, ... }: {
    sops.secrets.soju-password = { };
    programs.senpai = {
      enable = true;
      config = {
        nickname = "mxtw@senpai";
        password-cmd = [ "cat" config.sops.secrets.soju-password.path ];
        address = "ircs://bouncer.macks.cloud:6698";
        typings = false;
        colors.nicks = "base";
        colors.unread = "#fabd2f";
        shortcuts = {
          "Alt+n" = "buffer-next-unread";
          "Alt+p" = "buffer-previous-unread";
          "Alt+d" = "scroll-next-highlight";
          "Alt+u" = "scroll-previous-highlight";
          "Control+r" = "search-editor";
        };
        pane-widths = {
          channels = -16;
          members = -16;
        };
      };
    };
  };
}
