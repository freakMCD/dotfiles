{ config, lib, pkgs, ... }:

let
  nchatDir = "${config.xdg.configHome}/nchat";

  uiConf = pkgs.writeText "nchat-ui.conf" ''
    desktop_notify_enabled=1
    desktop_notify_inactive=1
    desktop_notify_active_current=0
    desktop_notify_active_noncurrent=0
    desktop_notify_connectivity=0
    desktop_notify_command=${pkgs.libnotify}/bin/notify-send 'nchat' 'New message'
    notify_every_unread=0
    mark_read_when_inactive=0
    online_status_dynamic=1
    status_broadcast=0
  '';

  keyConf = pkgs.writeText "nchat-key.conf" ''
    quit=KEY_NONE
  '';
in
{
  home.activation.nchatConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.coreutils}/bin/install -d -m 0700 ${lib.escapeShellArg nchatDir}
    run ${pkgs.coreutils}/bin/install -T -m 0600 ${uiConf} \
      ${lib.escapeShellArg "${nchatDir}/ui.conf"}
    run ${pkgs.coreutils}/bin/install -T -m 0600 ${keyConf} \
      ${lib.escapeShellArg "${nchatDir}/key.conf"}
  '';
}
