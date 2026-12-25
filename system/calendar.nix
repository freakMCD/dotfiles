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

  # The alerts are shown by nowkey (home/services/nowkey.nix)
}
