{config, ...}:
{
  imports = [
    ./hyprland-update.nix
    ./tv-renew-token.nix
    ./firefox-bookmarks-backup.nix
    ./reader-ninja.nix
  ];

  services = {
    udiskie = { enable = true; };

    fnott = {
      enable = true;
      settings = {
          main = {
              # Layout
              layer = "overlay";
              edge-margin-vertical = 0;
              edge-margin-horizontal = 0;
              max-width = 400;
              max-height = 400;
              padding-vertical = 8;
              padding-horizontal = 12;
              default-timeout = 60;
              idle-timeout = 60; # keep them on screen while I'm away
              max-icon-size = 64;

              # Fonts
              summary-font = "JetBrainsMono Nerd Font:weight=bold:size=13";
              body-font = "JetBrainsMono Nerd Font:size=12";

              # Colors
              background = "${config.colors.bg0}ee";
              border-color = "${config.colors.accent}ff";
              summary-color = "${config.colors.white}ff";
              body-color = "${config.colors.white}dd";

              # Progress bar customization
              progress-color = "${config.colors.accent}cc";
              progress-bar-height = 6;

              # Text formatting
              title-format = "";
              summary-format = "<b>%s</b>";
          };

          # Urgency-specific overrides
          low = {
            background = "${config.colors.bg0}cc";
            border-size = 0;
          };

          critical = {
            background = "${config.colors.d_red}ee";
            border-color = "${config.colors.red}ff";
            summary-color = "${config.colors.yellow}ff";
            border-size = 2;
            progress-color = "${config.colors.red}ff";
          };
        };
      };
  };
}
