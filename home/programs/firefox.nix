{ config, pkgs, lib, ...}:
let
  lockedPrefs = prefs:
    builtins.mapAttrs (_: value: {
      Value = value;
      Status = "locked";
    }) prefs;
in
{
    programs.firefox = {
      enable = true;
      policies = {
          ExtensionSettings = {
            "uBlock0@raymondhill.net" = {
              default_area = "menupanel";
              install_url =
                "https://addons.mozilla.org/en-US/firefox/downloads/latest/ublock-origin/latest.xpi";
              installation_mode = "force_installed";
            };
          };
          BlockAboutAddons = true;
          BlockAboutConfig = true;
          DisableFirefoxAccounts = true;
          DisableFirefoxStudies = true;
          DisableTelemetry = true;
          DontCheckDefaultBrowser = true;
          GenerativeAI.Enabled = false;
          Homepage = { StartPage = "previous-session"; };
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
          WebsiteFilter = { Block = [ "*://*.youtube.com/*" "*://web.whatsapp.com/*" "*://my.nextdns.io/*" ]; };


          Preferences = lockedPrefs {
            "browser.quitShortcut.disabled" = true;
            "accessibility.browsewithcaret_shortcut.enabled" = false;
            "browser.aboutConfig.showWarning" = false;
            "browser.cache.disk.enable" = false;
            "browser.sessionstore.resume_from_crash" = false;
            "browser.tabs.groups.enabled" = false;
            "browser.urlbar.suggest.engines" = false;
            "browser.urlbar.suggest.history" = false;
            "browser.uidensity" = 1;
            "general.smoothScroll" = false;
            "media.autoplay.default" = 5;
            "network.trr.mode" = 5;
            "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
            "ui.key.menuAccessKeyFocuses" = false;
            "widget.use-xdg-desktop-portal.file-picker" = 2;
          };

          "3rdparty".Extensions."uBlock0@raymondhill.net" = {
            toOverwrite = {
              filters = [
                "! Hide the WhatsApp navigation sidebar"
                ''web.whatsapp.com##header:has([data-testid="navbar-primary-section"])''

                "! Remove its reserved width"
                ''web.whatsapp.com##:root:style(--navbar-width: 0px !important;)''

                "! Remove leftover separators"
                ''web.whatsapp.com##[data-testid="drawer-left"],[data-testid="drawer-middle"]:style(border-inline-start-width: 0 !important;)''
              ];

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



      profiles.default = {
        id=0;
        name = "edwin";
        isDefault = true;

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
              urls = [{ template = "https://noai.duckduckgo.com/?q={searchTerms}"; }];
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
        };
       };
      };
    };
}
