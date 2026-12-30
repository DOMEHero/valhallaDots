{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.valhallaDots;
  sddm = config.services.displayManager.sddm;
  packages = import ./packages.nix pkgs;
in
{
  options.valhallaDots = {
    enable = lib.mkEnableOption "the Valhalla Hyprland desktop and its system dependencies";
    sddm.enable = lib.mkEnableOption "SDDM with the Valhalla greeter";
    grub = {
      enable = lib.mkEnableOption "the Valhalla theme for an existing GRUB installation";
      fontSize = lib.mkOption {
        type = lib.types.ints.between 1 255;
        default = 42;
        description = "Font size used by the Valhalla GRUB theme.";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.enable || cfg.sddm.enable) {
      fonts.packages = [ packages.fonts ];
    })

    (lib.mkIf cfg.enable {
      programs.hyprland.enable = true;
      # Home Manager installs Hyprlock. Its NixOS module also starts Hypridle
      # in every graphical session, including unrelated compositors.
      security.pam.services.hyprlock = { };

      assertions = [
        {
          assertion = lib.versionAtLeast config.programs.hyprland.package.version "0.57";
          message = "The Valhalla desktop requires Hyprland 0.57 or newer.";
        }
      ];

      services.udev.packages = [ pkgs.brightnessctl ];
      security.rtkit.enable = lib.mkDefault true;
      services.pipewire = {
        enable = lib.mkDefault true;
        pulse.enable = lib.mkDefault true;
      };
    })

    (lib.mkIf cfg.sddm.enable {
      services.displayManager.sddm = {
        enable = true;
        wayland.enable = lib.mkDefault (!config.services.xserver.enable);
        theme = "${packages.sddm-theme}/share/sddm/themes/valhalla";
        extraPackages = packages.sddm-theme.propagatedBuildInputs;
        settings.General.GreeterEnvironment = lib.mkDefault (
          lib.concatStringsSep "," (
            [
              "QML2_IMPORT_PATH=${packages.sddm-theme}/share/sddm/themes/valhalla/components"
              "QT_IM_MODULE=qtvirtualkeyboard"
            ]
            ++ lib.optional (
              sddm.wayland.enable && sddm.wayland.compositor == "kwin"
            ) "QT_WAYLAND_SHELL_INTEGRATION=layer-shell"
          )
        );
      };
    })

    (lib.mkIf cfg.grub.enable {
      assertions = [
        {
          assertion = config.boot.loader.grub.enable;
          message = "valhallaDots.grub.enable requires boot.loader.grub.enable.";
        }
      ];

      boot.loader.grub.theme = pkgs.callPackage ./grub-theme.nix { inherit (cfg.grub) fontSize; };
    })
  ];
}
