{ config, pkgs, ... }:
let
  c = config.colors;
in
{
  programs.wlogout = {
    enable = true;

    layout = [
      {
        label = "suspend";
        action = "${pkgs.systemd}/bin/systemctl suspend";
        text = "Suspend";
      }
      {
        label = "reboot";
        action = "${pkgs.systemd}/bin/systemctl reboot";
        text = "Restart";
      }
      {
        label = "shutdown";
        action = "${pkgs.systemd}/bin/systemctl poweroff";
        text = "Shutdown";
      }
    ];

    style = ''
      * {
        font-family: monospace;
        font-size: 15px;
        background-image: none;
        box-shadow: none;
        text-shadow: none;
        transition: none;
      }

      window {
        background-color: #${c.bg0};
      }

      button {
        color: #${c.white};
        background-color: #${c.bg1};
        border: 1px solid #${c.bg3};
        border-radius: 0;
        margin: 6px;
        padding: 20px 12px;
        outline-style: none;
      }

      button:hover {
        color: #${c.fg0};
        background-color: #${c.bg2};
        border-color: #${c.gray};
      }

      button:focus {
        color: #${c.accent};
        background-color: #${c.bg1};
        border-color: #${c.accent};
        box-shadow: inset 0 0 14px alpha(#${c.accent}, 0.4);
      }

      button:active {
        color: #${c.fg0};
        background-color: #${c.bg3};
        border-color: #${c.accent2};
      }
    '';
  };
}
