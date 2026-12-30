{
  runCommand,
  buildPackages,
  fontSize ? 42,
}:

runCommand "valhalla-grub-theme-${toString fontSize}"
  { nativeBuildInputs = [ buildPackages.grub2 ]; }
  ''
    mkdir -p "$out"
    cp ${../grub/valhalla}/*.png "$out/"
    grub-mkfont -s ${toString fontSize} -o "$out/CyberpunkWaifus.pf2" ${../fonts/CyberpunkWaifus.ttf}
    substitute ${../grub/valhalla/theme.txt} "$out/theme.txt" \
      --replace-fail "CyberpunkWaifus 42.pf2" "CyberpunkWaifus Regular ${toString fontSize}"
  ''
