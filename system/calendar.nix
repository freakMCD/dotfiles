{ pkgs, ... }:
{
  programs.dconf.enable = true;

  services.gnome = {
    evolution-data-server.enable = true;
    gnome-online-accounts.enable = true;
    gnome-keyring.enable = true;
    gcr-ssh-agent.enable = false; # don't touch SSH_AUTH_SOCK
  };

  environment.systemPackages = [ pkgs.gnome-online-accounts-gtk ];

  # NixOS installs this unit but doesn't start it
  systemd.user.services.evolution-alarm-notify.wantedBy = [
    "graphical-session.target"
  ];
  # fnott can't give a sound to a single program, so listen for the reminders
  systemd.user.services.calendar-sound = {
    description = "Play a sound for calendar reminders";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    path = with pkgs; [ dbus pipewire ];
    serviceConfig.Restart = "on-failure";
    script = ''
      dbus-monitor --session "interface='org.freedesktop.Notifications',member='Notify'" |
        while read -r line; do
          if [[ $line == *'"org.gnome.Evolution-alarm-notify"'* ]]; then
            pw-play ${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga || true
          fi
        done
    '';
  };
}
