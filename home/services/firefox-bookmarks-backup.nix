{ config, pkgs, ... }:

{
  systemd.user.services.firefox-bookmarks-backup = {
    Unit.Description = "Back up Firefox bookmarks to Google Drive";

    Service = {
      Type = "oneshot";
      TimeoutStartSec = "5min";

      ExecStart = pkgs.writeShellScript "firefox-bookmarks-backup" ''
        exec ${pkgs.rclone}/bin/rclone copy \
          "${config.home.homeDirectory}/.config/mozilla/firefox/default/bookmarkbackups" \
          "drive:Backups/Firefox-bookmarks" \
          --retries 3
      '';
    };
  };

  systemd.user.timers.firefox-bookmarks-backup = {
    Unit.Description = "Back up Firefox bookmarks every four hours";

    Timer = {
      OnCalendar = "*-*-* 00/4:00:00";
      Persistent = true;
    };

    Install.WantedBy = [ "timers.target" ];
  };
}
