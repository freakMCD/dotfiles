{ config, pkgs, ... }:

let
  checkHyprlandUpdate = pkgs.writeShellApplication {
    name = "check-hyprland-update";

    runtimeInputs = with pkgs; [
      coreutils
      libnotify
      nix
    ];

    text = ''
      system_flake='${config.home.homeDirectory}/nix#nixosConfigurations.nixos'
      unstable_flake='github:NixOS/nixpkgs/nixos-unstable'

      check_update() {
        local package="$1"
        local label="$2"
        local locked_attr="$3"
        local locked available state_dir state_file

        locked="$(nix eval --raw "$system_flake.$locked_attr")" || return 1
        available="$(nix eval --raw "$unstable_flake#$package.version")" || return 1

        printf '%s\n  Locked: %s\n  Available: %s\n' \
          "$label" "$locked" "$available"

        if [[ "$locked" == "$available" ]]; then
          return 0
        fi

        state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/$package-update-check"
        state_file="$state_dir/notified-version"
        mkdir -p "$state_dir" || return 1

        if [[ ! -f "$state_file" ]] ||
           [[ "$(<"$state_file")" != "$available" ]]; then
          notify-send \
            "$label update available" \
            "$locked → $available is now in nixos-unstable" || return 1

          printf '%s\n' "$available" > "$state_file"
        fi
      }

      status=0

      check_update hyprland Hyprland config.programs.hyprland.package.version ||
        status=1
      check_update nchat nchat pkgs.nchat.version ||
        status=1

      exit "$status"
    '';
  };
in
{
  home.packages = [ checkHyprlandUpdate ];

  systemd.user.services.hyprland-update-check = {
    Unit.Description = "Check for Hyprland updates in nixos-unstable";

    Service = {
      Type = "oneshot";
      ExecStart =
        "${checkHyprlandUpdate}/bin/check-hyprland-update";
    };
  };

  systemd.user.timers.hyprland-update-check = {
    Unit.Description = "Periodically check for Hyprland updates";

    Timer = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "30m";
    };

    Install.WantedBy = [ "timers.target" ];
  };
}
