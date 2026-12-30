pkgs: rec {
  fonts = pkgs.runCommand "valhalla-fonts" { } ''
    install -Dm644 -t "$out/share/fonts/truetype" ${../fonts}/*.ttf
  '';

  # Keep the whole portrait in frame, with soft edges over a wider backdrop.
  wallpaper = pkgs.runCommand "valhalla-jill.png" {
    nativeBuildInputs = [ pkgs.buildPackages.imagemagick ];
  } ''
    portrait=${../dots/vicinae/themes/valhalla.jpg}
    magick "$portrait" -gravity center -resize '640x360^' -extent 640x360 \
      -blur 0x16 -modulate 55,85 -resize 2560x1440 \
      \( "$portrait" -resize x1440 -alpha set -channel A \
         -fx 'min(1,min(i,w-1-i)/160)' +channel \) \
      -compose over -composite PNG24:"$out"
  '';

  sddm-theme = pkgs.callPackage ../sddm/valhalla { };
  sddm-preview = sddm-theme.test;

  grub-theme = pkgs.callPackage ./grub-theme.nix { };
}
