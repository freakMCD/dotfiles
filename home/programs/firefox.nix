{ config, pkgs, lib, ...}:
let
  lockedPrefs = prefs:
    builtins.mapAttrs (_: value: {
      Value = value;
      Status = "locked";
    }) prefs;
  noDiskCache = {
    "browser.cache.disk.enable" = false;
    "dom.serviceWorkers.enabled" = false;
  };

  # `firefox` can only open Claude. `firefox-web` is the normal browser: the
  # same policies with another filter, and my old profile.
  webPackage = config.programs.firefox.finalPackage.override (old: {
    extraAutoConfig = "";
    extraPrefsFiles = [ ];
    extraPolicies = old.extraPolicies // {
      Homepage.StartPage = "none";
      # Claude has its own browser
      WebsiteFilter.Block = [ "*://*.claude.ai/*" "*://*.twitch.tv/*" ];
    };
  });
  # Shows the window it already has, over whatever I was doing. While I study it
  # stays closed: links wait in a list, and open with it when I am free.
  firefoxWeb = pkgs.writeShellScriptBin "firefox-web" ''
    later="$HOME/.local/state/firefox-web-later"

    # show CLASS COMMAND [URL...]
    show() {
      local class=$1; shift
      if hyprctl clients -j | grep -q "\"class\": \"$class\""; then
        if (( $# > 1 )); then "$@"; fi
        hyprctl dispatch "hl.dsp.focus({ window = \"class:$class\" })"
      else
        "$@"
      fi
    }
    claude() { firefox --name firefox "$@"; }
    web() {
      ${webPackage}/bin/firefox -P ${config.programs.firefox.profiles.default.name} --name firefox-web "$@"
    }

    studying() {
      local now=$(date +%H%M)
      [[ $now > 0659 && $now < 1230 ]] ||
        [[ $(date +%u) != 7 && $now > 1259 && $now < 1750 ]]
    }

    case "$1" in
      https://claude.ai/*)
        show firefox claude "$@"
        exit ;;
    esac

    if studying; then
      case "$1" in
        "")
          notify-send "Study time" "Ask Claude, or write it down for 19:30"
          exit ;;
        http://* | https://*)
          mkdir -p "$(dirname "$later")"
          printf '%s\n' "$@" >> "$later"
          notify-send "Saved for your free time" "$1"
          exit ;;
      esac  # anything else is a mail or a file of mine
    elif [[ -s $later ]]; then
      mapfile -t saved < <(sort -u "$later")
      : > "$later"
      set -- "$@" "''${saved[@]}"
    fi

    show firefox-web web "$@"
  '';

  linksToWeb = pkgs.writeText "links-to-web.js" ''
    // Links clicked in Claude open in firefox-web. Typed addresses stay blocked.
    // If an update breaks this, the links are just blocked, as without it.
    try {
      const { WebsiteFilter } = ChromeUtils.importESModule(
        "resource:///modules/policies/WebsiteFilter.sys.mjs"
      );
      const { setTimeout } = ChromeUtils.importESModule(
        "resource://gre/modules/Timer.sys.mjs"
      );
      const check = WebsiteFilter.shouldLoad;

      const openOutside = url => {
        const file = Cc["@mozilla.org/file/local;1"].createInstance(Ci.nsIFile);
        file.initWithPath("${firefoxWeb}/bin/firefox-web");
        const process = Cc["@mozilla.org/process/util;1"].createInstance(Ci.nsIProcess);
        process.init(file);
        process.runw(false, [url], 1);
      };

      // A link with its own tab leaves it empty
      const closeEmptyTab = context => {
        const browser = context?.top.embedderElement;
        const tabs = browser?.ownerDocument.defaultView.gBrowser;
        const tab = tabs?.getTabForBrowser(browser);
        if (tab && !/^https?:/.test(browser.currentURI.spec)) {
          setTimeout(() => tabs.removeTab(tab, { animate: false }), 0);
        }
      };

      WebsiteFilter.shouldLoad = function (location, loadInfo) {
        const answer = check.call(this, location, loadInfo);
        try {
          if (answer == Ci.nsIContentPolicy.REJECT_POLICY &&
              loadInfo.externalContentPolicyType == Ci.nsIContentPolicy.TYPE_DOCUMENT &&
              /^https?:/.test(location.spec) &&
              loadInfo.hasValidUserGestureActivation &&
              !loadInfo.triggeringPrincipal.isSystemPrincipal) {
            openOutside(location.spec);
            closeEmptyTab(loadInfo.targetBrowsingContext || loadInfo.browsingContext);
            return Ci.nsIContentPolicy.REJECT_REQUEST; // no error page
          }
        } catch (e) {
          Cu.reportError(e);
        }
        return answer;
      };
    } catch (e) {
      Cu.reportError(e);
    }
  '';
  webMimeTypes = [
    "text/html"
    "application/xhtml+xml"
    "x-scheme-handler/http"
    "x-scheme-handler/https"
  ];
in
{
    home.packages = [ firefoxWeb ];

    xdg.desktopEntries.firefox-web = {
      name = "Web (Firefox)";
      genericName = "Web Browser";
      exec = "firefox-web %U";
      icon = "firefox";
      categories = [ "Network" "WebBrowser" ];
      mimeType = webMimeTypes;
    };

    # Links from mail and PDFs open in the normal browser
    xdg.mimeApps.defaultApplications =
      lib.genAttrs webMimeTypes (_: [ "firefox-web.desktop" ]);

    programs.firefox = {
      enable = true;
      package = pkgs.firefox.override {
        extraAutoConfig = ''pref("general.config.sandbox_enabled", false);'';
        extraPrefsFiles = [ linksToWeb ];
      };
      policies = {
          ExtensionSettings = {
            "uBlock0@raymondhill.net" = {
              default_area = "menupanel";
              install_url =
                "https://addons.mozilla.org/en-US/firefox/downloads/latest/ublock-origin/latest.xpi";
              installation_mode = "force_installed";
            };
            "@unhookng" = {
              install_url =
                "https://addons.mozilla.org/firefox/downloads/latest/unhook-ng/latest.xpi";
              installation_mode = "force_installed";
              default_area = "menupanel";
            };
          };
          BlockAboutAddons = true;
          BlockAboutConfig = true;
          DisableFirefoxAccounts = true;
          DisableFirefoxStudies = true;
          DisablePrivateBrowsing = true;
          DisableSafeMode = true;
          DisableTelemetry = true;
          DontCheckDefaultBrowser = true;
          GenerativeAI.Enabled = false;
          Homepage = {
            URL = "https://claude.ai/new";
            StartPage = "homepage";
            Locked = true;
          };
          NewTabPage = false;
          OfferToSaveLogins = false;
          PasswordManagerEnabled = false;
          PictureInPicture = {
            Enabled = false;
            Locked = true;
          };
          SearchSuggestEnabled = false;
          StartDownloadsInTempDirectory = true;
          PromptForDownloadLocation = true;
          WebsiteFilter = {
            Block = [ "<all_urls>" ];
            Exceptions = [
              "https://*.claude.ai/*"
              "https://*.claude.com/*"
              # artifacts and widgets
              "https://*.claudeusercontent.com/*"
              "https://*.claudemcpcontent.com/*"
              # signing in
              "https://accounts.google.com/*"
              "https://challenges.cloudflare.com/*"
              "https://*.hcaptcha.com/*"
            ];
          };

          Preferences = lockedPrefs {
            "browser.quitShortcut.disabled" = true;
            "accessibility.browsewithcaret_shortcut.enabled" = false;
            "browser.aboutConfig.showWarning" = false;
            "browser.sessionstore.resume_from_crash" = false;
            "browser.tabs.groups.enabled" = false;
            "browser.urlbar.suggest.engines" = false;
            "browser.urlbar.suggest.history" = false;
            "browser.uidensity" = 1;
            "general.smoothScroll" = false;
            "media.autoplay.default" = 5;
            "network.dnsCacheExpiration" = 0;
            "network.trr.mode" = 5;
            "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
            "ui.key.menuAccessKeyFocuses" = false;
            "widget.use-xdg-desktop-portal.file-picker" = 2;
          };

          "3rdparty".Extensions."uBlock0@raymondhill.net" = {
            toOverwrite = {
              # Reuse your complete existing list selection.
              filterLists =
                config.programs.firefox.profiles.default.extensions.settings
                  ."uBlock0@raymondhill.net".settings.selectedFilterLists;
            };

            # Prevent access to the dashboard, including My filters.
            disableDashboard = true;

            # Hide per-site switches, including cosmetic filtering.
            disabledPopupPanelParts = [ "extraTools" ];
          };
      };

      profiles.claude = {
        id = 1;
        isDefault = true;
        settings = noDiskCache;
        userChrome = config.programs.firefox.profiles.default.userChrome + ''
          /* Only Claude: no address bar, and tabs only when there are two */
          #nav-bar { display: none !important; }
          #TabsToolbar { margin-right: 0 !important; }
          #TabsToolbar:not(:has(.tabbrowser-tab ~ .tabbrowser-tab)) { display: none !important; }
        '';
      };

      profiles.default = {
        id=0;
        name = "edwin";
        isDefault = false; # opened with firefox-web
        settings = noDiskCache;

        userChrome = ''
          :root {
            --tabs-toolbar-height: 28px;
            --nav-bar-overlap-adjustment: 8px;
          }

          /* Nav bar */
          #nav-bar, .urlbar-background, #sidebar-box, findbar, #navigator-toolbox { background: #${config.colors.bg0} !important; }

          #nav-bar {
            margin-left: 80vw !important;
            margin-top: calc( 0px - var(--tabs-toolbar-height) - var(--nav-bar-overlap-adjustment) ) !important;
          }

          #navigator-toolbox { border: 0px !important; }

          #TabsToolbar {
            margin-right: 20vw !important;
            min-height: var(--tabs-toolbar-height) !important;
            max-height: var(--tabs-toolbar-height) !important;
          }

          .tabbrowser-tab {
            padding-inline: 1px !important;
            margin-inline: -1px !important;
          }
          .tab-content { padding-inline: 4px !important; }
          .tab-background { border-radius: 0px !important; }

          /* URL bar */
          #urlbar-container {
            width: auto !important;
            --urlbar-container-height: var(--tabs-toolbar-height) !important;
          }

          .urlbar-input-container {
            height: 32px !important;
            align-items: center !important;
          }

          #urlbar-input {
              font-size: 0.85em !important;
          }

          #urlbar {
            --urlbar-height: var(--tabs-toolbar-height) !important;
            top: unset !important;
          }

          #urlbar[breakout-extend] {
            inset-inline: 20vw !important;
            width: unset !important;
            align-self: flex-start !important;
          }

          /* Hide buttons of Tabbar and urlbar */
          .searchmode-switcher, #stop-reload-button, #tabs-newtab-button, .titlebar-buttonbox, .titlebar-spacer, .tabbrowser-tab .tab-close-button, #alltabs-button, #urlbar-zoom-button, #reader-mode-button, #trust-icon-container, #translations-button, #back-button, #forward-button, #PanelUI-button, #tracking-protection-icon-container, .identity-box-button, .tab-icon-stack { display: none !important; }

          #star-button-box,
          .unified-extensions-item-row-wrapper {
              padding: 0 !important;
              margin: 0 !important;
              width: 14px !important;
              align-items: center !important;
          }
        '';

        search = {
          force = true;
          default = "ddgnoai";
          engines = {
          ddgnoai = {
            urls = [{
              template = "https://noai.duckduckgo.com/";
              params = [
                { name = "q";   value = "{searchTerms}"; }
                { name = "kl";  value = "wt-wt"; }  # no region bias
                { name = "kp";  value = "-1"; }     # moderate safe search
                { name = "kz";  value = "-1"; }     # instant answers off
                { name = "kc";  value = "-1"; }     # no auto-loaded images
                { name = "kf";  value = "-1"; }     # favicons off
                { name = "kav"; value = "-1"; }     # no auto-loading results
                { name = "kn";  value = "-1"; }     # same window
                { name = "k1";  value = "-1"; }     # ads off
                { name = "ko";  value = "-2"; }     # header off

                { name = "kaf";  value = "1"; }     # full URLs
                { name = "kw";  value = "w"; }     # wide results

                { name = "k7"; value = config.colors.bg0; }       # background
                { name = "k8"; value = config.colors.fg1; }       # text
                { name = "k9"; value = config.colors.b_blue; }    # links
                { name = "kaa"; value = config.colors.muted_white; } # visited links
                { name = "kx"; value = config.colors.b_green; }   # URL color
              ];
            }];
            definedAliases = [ "ddg" ];
          };

            nixpkgs = {
              urls = [ { template = "https://search.nixos.org/packages?&query={searchTerms}"; } ];
              definedAliases = [ "@np" ];
            };

            gitHub-code = {
              urls = [ { template = "https://github.com/search?q={searchTerms}&type=code"; } ];
              definedAliases = [ "@gh" ];
            };
            searchix = {
              urls = [{template = "https://searchix.ovh/?query={searchTerms}"; }];
              definedAliases = ["@sn"];
            };
          };
        };
      extensions = {
        force = true;
        settings = {
          "uBlock0@raymondhill.net".settings =
            let
              importedLists = [
                "https://raw.githubusercontent.com/DandelionSprout/adfilt/refs/heads/master/LegitimateURLShortener.txt"
                "https://raw.githubusercontent.com/laylavish/uBlockOrigin-HUGE-AI-Blocklist/main/list.txt"
              ];
            in
            {
              advancedUserEnabled = true;
              cloudStorageEnabled = false;
              importedLists = importedLists;
              externalLists = lib.concatStringsSep "\n" importedLists;
              selectedFilterLists = [
                ## ----- Builtin -----
                "user-filters"
                "ublock-filters"
                "ublock-badware"
                "ublock-privacy"
                "ublock-quick-fixes"
                "ublock-unbreak"
                ## ----- Ads -----
                "easylist"
                ## ----- Privacy -----
                "easyprivacy"
                "adguard-spyware-url"
                "block-lan"
                ## ----- Malware -----
                "urlhaus-1"
                ## ----- Multipurpose -----
                "plowe-0"
                "dpollock-0"
                ## ----- Cookie Notices -----
                "fanboy-cookiemonster"
                "ublock-cookies-easylist"
                ## ------ Social -----
                "fanboy-social"
                ## ----- Annoyances -----
                "easylist-chat"
                "easylist-newsletters"
                "easylist-notifications"
                "easylist-annoyances"
                ### ----- uBlock -----
                "ublock-annoyances"
              ]
              ++ importedLists;
            };
          "@unhookng".settings = {
            hideHomeFeed = true;
            hideSubscriptions = true;
            hideVideoSidebar = true;
            hideRecommended = true;
            hideEndScreenCards = true;
            hideShorts = true;
            hideComments = true;
            hideExplore = true;
            hideMoreFromYT = true;
            hideLiveChat = true;
            hidePlaylist = true;
            hideFundraiser = true;
            hideProfilePhotos = true;   # comments are already hidden
            hideMixes = true;
            hideMerch = true;
            hideEventTickets = true;
            hideNotifications = true;
          };
        };
       };
      };
    };
}
