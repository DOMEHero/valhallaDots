{
  lib,
  stdenvNoCC,
  kdePackages,
  makeWrapper,
  runCommand,
  gitRev ? "unknown",
  theme ? "valhalla",
  theme-overrides ? { },
  extraBackgrounds ? [ ],
  withWayland ? true,
  withLayerShellQt ? true,
}:

let
  qtPackages = with kdePackages; [
    qtmultimedia
    qtsvg
    qtvirtualkeyboard
  ];
  sddm = kdePackages.sddm.override {
    extraPackages =
      qtPackages
      ++ lib.optional withWayland kdePackages.qtwayland
      ++ lib.optional withLayerShellQt kdePackages.layer-shell-qt;
  };
in
stdenvNoCC.mkDerivation (final: {
  pname = "valhalla";
  version = lib.substring 0 8 gitRev;
  src = lib.cleanSource ./.;
  propagatedBuildInputs = qtPackages;
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall
    themeDir="$out/share/sddm/themes/valhalla"
    mkdir -p "$themeDir"
    cp -r LICENSE Main.qml metadata.desktop qmldir backgrounds components configs docs fonts icons "$themeDir/"
    substituteInPlace "$themeDir/metadata.desktop" \
      --replace-fail "ConfigFile=configs/valhalla.conf" "ConfigFile=configs/${theme}.conf"
    substituteInPlace "$themeDir/components/LayoutSelector.qml" \
      --replace-fail '/usr/share/sddm/flags/' 'file:${kdePackages.sddm.unwrapped}/share/sddm/flags/'
    printf '%s\n' ${lib.escapeShellArg (lib.generators.toINI { } theme-overrides)} \
      >> "$themeDir/configs/${theme}.conf"
    ${lib.concatMapStringsSep "\n" (bg: ''cp ${bg} "$themeDir/backgrounds/"'') extraBackgrounds}
    runHook postInstall
  '';

  passthru.test =
    runCommand "test-sddm-valhalla"
      {
        nativeBuildInputs = [ makeWrapper ];
        meta.mainProgram = "test-sddm-valhalla";
      }
      ''
        mkdir -p "$out/bin"
        themeDir="${final.finalPackage}/share/sddm/themes/valhalla"
        makeWrapper ${sddm}/bin/sddm-greeter-qt6 "$out/bin/test-sddm-valhalla" \
          --prefix QML2_IMPORT_PATH : "$themeDir/components" \
          --set QT_IM_MODULE qtvirtualkeyboard \
          --add-flag --test-mode --add-flag --theme --add-flag "$themeDir"
        ln -s test-sddm-valhalla "$out/bin/test-sddm-silent"
      '';

  meta.license = lib.licenses.gpl3Plus;
})
