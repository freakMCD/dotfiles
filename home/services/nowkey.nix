{ pkgs, ... }:

let
  # SUPER + TAB: opens what the calendar says I should be doing now
  nowkey = pkgs.stdenvNoCC.mkDerivation {
    name = "nowkey";
    src = ../../scripts/helpers/nowkey;
    dontUnpack = true;

    nativeBuildInputs = with pkgs; [ wrapGAppsNoGuiHook gobject-introspection ];
    buildInputs = with pkgs; [
      (python3.withPackages (ps: [ ps.pygobject3 ]))
      evolution-data-server
    ];

    installPhase = "install -Dm755 $src $out/bin/nowkey";
    preFixup = ''
      gappsWrapperArgs+=(
        --suffix PATH : /run/current-system/sw/bin
        --prefix PATH : ${pkgs.lib.makeBinPath (with pkgs; [ libnotify pipewire procps systemd ])}
      )
    '';
  };
in
{
  home.packages = [ nowkey ];

  systemd.user.services.nowkey-alerts = {
    Unit = {
      Description = "Calendar alerts";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${nowkey}/bin/nowkey alerts";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.nowkey-sync = {
    Unit.Description = "Read today's plan from the synced calendars";
    Service = {
      Type = "oneshot";
      ExecStart = "${nowkey}/bin/nowkey sync";
    };
  };

  systemd.user.timers.nowkey-sync = {
    Unit.Description = "Refresh today's plan";
    Timer = {
      OnStartupSec = "1m";
      OnUnitActiveSec = "10m";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
