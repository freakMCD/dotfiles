{lib, config, ... }:

{
  options.dotfiles = lib.mkOption {
      type = lib.types.path;
      apply = toString;
      default = "${config.home.homeDirectory}/nix/dotfiles/";
  };

  options.colors = lib.mkOption {
    type = lib.types.attrs;
    description = "Theme configuration including color palette.";
  };

  config = {
    colors = {
      bg0            = "090505";
      bg1            = "0F0F0F";
      bg2            = "1d2021";
      bg3            = "282828";
      bg4            = "32302f";
      gray           = "928374";

      fg0            = "fbf1c7";
      fg1            = "ebdbb2";

      muted_white    = "bdae93";
      red            = "cc241d";
      green          = "98971a";
      yellow         = "d79921";
      blue           = "458588";
      magenta        = "b16286";
      cyan           = "689d6a";
      white          = "d5c4a1";

      b_red     = "fb4934";
      b_green   = "b8bb26";
      b_yellow  = "fabd2f";
      b_blue    = "83a598";
      b_magenta = "d3869b";
      b_cyan    = "8ec07c";
      b_white   = "a89984";

      d_red = "1f0706";

      orange    = "d65d0e";
      b_orange  = "fe8019";

      true_cyan      = "4fa8b8";
      b_true_cyan    = "7cc9d6";

      # Borders and highlights, the same as in hypr/neon.lua
      accent         = "00f0ff";
      accent2        = "ff2bd6";
    };
  };
}
