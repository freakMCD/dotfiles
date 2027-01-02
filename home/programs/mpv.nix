{ pkgs, ... }:
{
  programs.mpv = {
    enable = true;

    # Without yt-dlp
    package = pkgs.mpv.override {
      youtubeSupport = false;
    };

    config = {
      # Video
      gpu-context = "wayland";
      hwdec = "vaapi";
      vo = "gpu-next";
      profile = "fast";

      # Playback
      fullscreen = true;
      save-position-on-quit = true;
      watch-later-options = "start"; # only the position
      idle = "no";

      # Interface
      force-window = true; # audio too, so that the keys work
      osd-duration = 2000;
    };

    bindings = {
      WHEEL_UP = "ignore";
      WHEEL_DOWN = "ignore";
    };
  };
}
