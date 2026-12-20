{ inputs, pkgs, ... }:
{ imports = [
    ./hardware-configuration.nix
    ./configuration.nix
    ./autologin.nix
    ./calendar.nix
    ./software.nix
    ./networking.nix
    ];
}
