{
  lib,
  pkgs,
  variant,
  weatherCity,
}:

let
  icons = ../icons;
  variantDir = ../waybarVariants + "/${variant}";
  scriptSource = ../dots/waybar/scripts;
  scripts = pkgs.stdenvNoCC.mkDerivation {
    pname = "valhalla-waybar-scripts";
    version = "1";
    src = scriptSource;
    nativeBuildInputs = [
      pkgs.makeWrapper
      (pkgs.python3.withPackages (ps: [ ps.requests ]))
      pkgs.bash
    ];
    installPhase = ''
      runHook preInstall
      install -Dm755 -t "$out/bin" *.py *.sh
      substituteInPlace "$out/bin/media_art.py" \
        --replace-fail '~/icons/tv.png' '${icons}/tv.png'
      patchShebangs "$out/bin"
      for script in "$out"/bin/media_*; do
        wrapProgram "$script" --prefix PATH : ${
          lib.makeBinPath [
            pkgs.playerctl
            pkgs.procps
            pkgs.coreutils
          ]
        }
      done
      runHook postInstall
    '';
  };
  weatherCommand = pkgs.writeShellScript "valhalla-weather" ''
    export VALHALLA_WEATHER_CITY=${lib.escapeShellArg (if weatherCity == null then "" else weatherCity)}
    export VALHALLA_WEATHER_KEY_FILE="''${XDG_CONFIG_HOME:-$HOME/.config}/valhalla/weather-api-key"
    exec ${scripts}/bin/weather.py
  '';
in
{
  "waybar/config.jsonc".text =
    lib.replaceStrings
      [
        "/home/karasevuy/icons"
        "~/.config/waybar/scripts/weather.py"
        "~/.config/waybar/scripts/"
        "flatpak run com.saivert.pwvucontrol"
        ''"width": ${lib.head (lib.splitString "x" variant)},''
      ]
      [
        "${icons}"
        "${weatherCommand}"
        "${scripts}/bin/"
        (lib.getExe pkgs.pwvucontrol)
        ""
      ]
      (
        if weatherCity == null then
          lib.replaceStrings [ "    \"custom/weather\",\n" ] [ "" ] (
            builtins.readFile (variantDir + "/config.jsonc")
          )
        else
          builtins.readFile (variantDir + "/config.jsonc")
      );

  "waybar/style.css".text =
    lib.replaceStrings [ "/home/karasevuy/icons" "@neolightblue" ] [ "${icons}" "@neonlightblue" ]
      (builtins.readFile (variantDir + "/style.css"));
}
