{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.valhallaDots;
  packages = import ./packages.nix pkgs;
  vicinaeTheme = builtins.fromJSON (builtins.readFile ../dots/vicinae/themes/valhalla.json);
  vicinaeDefaults = pkgs.writeText "valhalla-vicinae.json" (
    builtins.toJSON {
      theme = {
        light.name = "valhalla";
        dark.name = "valhalla";
      };
      font.normal = {
        family = "CyberpunkWaifus";
        size = 12;
      };
      launcher_window.opacity = 0.95;
    }
  );
  vicinaeServer = pkgs.writeShellScript "valhalla-vicinae" ''
    config_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/vicinae"
    if [[ ! -e "$config_dir/settings.json" ]]; then
      (set -o noclobber; printf '%s\n' '{"imports":["./valhalla.json"]}' > "$config_dir/settings.json")
    fi
    exec ${lib.getExe pkgs.vicinae} server
  '';
  wallpaper = pkgs.writeShellScript "valhalla-wallpaper" ''
    exec ${lib.getExe pkgs.swaybg} -m fill -i ${lib.escapeShellArg "${cfg.wallpaper}"}
  '';
in
{
  options.valhallaDots = {
    enable = lib.mkEnableOption "the Valhalla desktop configuration";
    waybarVariant = lib.mkOption {
      type = lib.types.enum [
        "1920x1080"
        "1366x768"
        "1280x720"
      ];
      default = "1920x1080";
      description = "Waybar layout preset. The bar stretches to the monitor width.";
    };
    wallpaper = lib.mkOption {
      type = lib.types.path;
      default = ../sddm/valhalla/backgrounds/valhalla.png;
      description = "Wallpaper for the Hyprland session.";
    };
    weatherCity = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "Shanghai";
      description = "WeatherAPI location. Null hides the Waybar weather widget.";
    };
    zed.enable = lib.mkEnableOption "Zed with the bundled settings";
    extraHyprlandConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Lua appended to the Valhalla Hyprland configuration.";
    };
  };

  config = lib.mkIf cfg.enable {
    fonts.fontconfig.enable = true;
    home.packages = [
      packages.fonts
      pkgs.nerd-fonts.symbols-only
      pkgs.brightnessctl
      pkgs.hyprlock
      pkgs.hyprshot
      pkgs.kitty
      pkgs.mako
      pkgs.playerctl
      pkgs.swappy
      pkgs.vicinae
      pkgs.waybar
      pkgs.wireplumber
      pkgs.wlogout
      pkgs.yazi
    ]
    ++ lib.optional cfg.zed.enable pkgs.zed-editor;

    xdg.enable = true;
    xdg.configFile = {
      "hypr/hyprland.lua".text =
        lib.replaceStrings
          [ "@vicinaeServer@" "@wallpaperCommand@" "@fileManager@" ]
          [
            "${vicinaeServer}"
            "${wallpaper}"
            (if cfg.zed.enable then "EDITOR=zeditor kitty yazi" else "kitty yazi")
          ]
          (builtins.readFile ./hyprland.lua)
        + cfg.extraHyprlandConfig;
      "hypr/hyprlock.conf".source = ../dots/hypr/hyprlock.conf;
      "kitty/kitty.conf".source = ../dots/kitty/kitty.conf;
      "mako/config".source = ../dots/mako/config;
      "vicinae/valhalla.json".source = vicinaeDefaults;
      "wlogout/layout".source = ../dots/wlogout/layout;
      "wlogout/style.css".text =
        lib.replaceStrings [ "/home/karasevuy/.config/wlogout/icons" ] [ "${../dots/wlogout/icons}" ]
          (builtins.readFile ../dots/wlogout/style.css);
    }
    // import ./waybar.nix {
      inherit lib pkgs;
      inherit (cfg) weatherCity;
      variant = cfg.waybarVariant;
    }
    // lib.optionalAttrs cfg.zed.enable { "zed/settings.json".source = ../dots/zed/settings.json; };

    xdg.dataFile."vicinae/themes/valhalla.toml".source =
      (pkgs.formats.toml { }).generate "valhalla.toml"
        {
          meta = {
            inherit (vicinaeTheme) name description;
            variant = vicinaeTheme.appearance;
            icon = "${../dots/vicinae/themes/valhalla.jpg}";
          };
          colors = {
            core = {
              inherit (vicinaeTheme.palette) background foreground;
              accent = vicinaeTheme.palette.cyan;
            };
            accents = removeAttrs vicinaeTheme.palette [
              "background"
              "foreground"
            ];
          };
        };
  };
}
