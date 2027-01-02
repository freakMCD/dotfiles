{ pkgs, ... }:

let
  reader-ninja = pkgs.stdenv.mkDerivation {
    name = "reader-ninja";
    src = ../../scripts/helpers/reader-ninja;
    dontUnpack = true;

    nativeBuildInputs = [ pkgs.wrapGAppsHook3 pkgs.gobject-introspection ];
    buildInputs = [
      pkgs.gtk3
      pkgs.gtk-layer-shell
      (pkgs.python3.withPackages (ps: [ ps.pygobject3 ps.pycairo ]))
    ];

    installPhase = "install -Dm755 $src $out/bin/reader-ninja";

    # for a new belt
    preFixup = ''
      gappsWrapperArgs+=(
        --prefix PATH : ${pkgs.pipewire}/bin
        --set READER_NINJA_SOUND ${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/complete.oga
      )
    '';
  };
in
{
  systemd.user.services.reader-ninja = {
    Unit = {
      Description = "A ninja climbs beside the PDF I'm reading";
      PartOf = "graphical-session.target";
      After = "graphical-session.target";
    };

    Service = {
      ExecStart = "${reader-ninja}/bin/reader-ninja";
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
