{config, pkgs, ...}:

{
  imports = [
    ./firefox.nix
    ./fzf.nix
    ./mpv.nix
    ./wlogout.nix
  ];

  programs = {
    git = {
      enable = true;
      settings = {
        credential.helper = "store --file ~/.my-credentials";
        user = {
          email = "vastagox@gmail.com";
          name = "Alex";
        };
      };
    };

    yazi = {
      enable = true;
      shellWrapperName = "yy";
      enableFishIntegration= true;
      keymap = {
        mgr.prepend_keymap = [
          {
            on = [ "g" "x" ];
            run = "cd /mnt/DATA/XDG";
            desc = "Go to XDG";
          }
        ];
      };

      settings = {
        log = { enabled = false; };
        mgr = {
          show_hidden = false;
          sort_dir_first = true;
          sort_by = "natural";
        };
        opener = {
          default = [{ run = ''xdg-open %s1''; orphan = true; }];
          image = [{ run = ''gthumb %s''; orphan = true; }];
          pdf = [{ run = ''zathura %s''; orphan = true; }];
          video = [{ run = ''mpv %s''; orphan = true; }];
          audio = [{ run = ''mpv %s''; orphan = true; }];
        };

        open.prepend_rules = [
          { mime = "image/*"; use = "image"; }
          { mime = "application/pdf"; use = "pdf"; }
          { mime = "video/*"; use = "video"; }
          { mime = "audio/*"; use = "audio"; }
        ];
      };
    };

    foot = {
        enable = true;
        server.enable = true;
        settings = {
            mouse-bindings.primary-paste = "none";
            main = {
                term = "foot";
                font = "JetBrainsMono Nerd Font Mono:size=12";
                workers = 0;
            };
            colors-dark = {
                background = config.colors.bg0;
                foreground = config.colors.white;
                regular0   = config.colors.bg1 ;
                regular1   = config.colors.red ;
                regular2   = config.colors.green ;
                regular3   = config.colors.yellow ;
                regular4   = config.colors.blue ;
                regular5   = config.colors.magenta ;
                regular6   = config.colors.cyan ;
                regular7   = config.colors.white ;
                bright0 = config.colors.gray;
                bright1 = config.colors.b_red;
                bright2 = config.colors.b_green;
                bright3 = config.colors.b_yellow;
                bright4 = config.colors.b_blue;
                bright5 = config.colors.b_magenta;
                bright6 = config.colors.b_cyan;
                bright7 = config.colors.b_white;
            };
        };
    };

    zathura = {
      enable = true;
      options = {
        adjust-open = "width";
        guioptions = "";
        scroll-step = 35;
        scroll-page-aware = true;
        scroll-full-overlap = 0.12;
        zoom-center = true;
        selection-clipboard = "clipboard";
        selection-notification = false;
        show-recent = 20;

        # Warm paper mode
        recolor = true;
        recolor-keephue = true;
        recolor-lightcolor = "#aaa181";
        recolor-darkcolor = "#12110f";
        # Keep embedded images in their original colors
        recolor-reverse-video = true;

        default-bg = "#aaa181";
        default-fg = "#12110f";

        render-loading = true;
        render-loading-bg = "#aaa181";
        render-loading-fg = "#12110f";

        # Status bar: quiet, with progress
        statusbar-bg = "#9c9375";
        statusbar-fg = "#12110f";
        statusbar-page-percent = true;
        statusbar-basename = true;

        # Search and command line
        inputbar-bg = "#9c9375";
        inputbar-fg = "#12110f";
        completion-bg = "#9c9375";
        completion-fg = "#12110f";
        completion-highlight-bg = "#5a3a22";
        completion-highlight-fg = "#e6dcbc";
        notification-bg = "#9c9375";
        notification-fg = "#12110f";

        # Table of contents (Tab)
        index-bg = "#aaa181";
        index-fg = "#12110f";
        index-active-bg = "#5a3a22";
        index-active-fg = "#e6dcbc";

        # Search matches
        highlight-color = "#c98a2b";
        highlight-active-color = "#a8481f";

      };
    };
    fuzzel = {
      enable = true;
      settings = {
        main = {
          font = "JetBrainsMono Nerd Font Mono:size=18";
          terminal = "footclient -e";
          lines = 20;
          width = 40;
          tabs = 4;
          horizontal-pad = 8;
          vertical-pad = 8;
          inner-pad = 4;
        };
        colors = {
          background = "${config.colors.bg1}da";
          selection = "${config.colors.bg3}ff";
        };
      };
    };
  };

  home.packages = with pkgs; [
    chafa
  ];
}
