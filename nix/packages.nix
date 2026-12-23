pkgs: rec {
  fonts = pkgs.runCommand "valhalla-fonts" { } ''
    install -Dm644 -t "$out/share/fonts/truetype" ${../fonts}/*.ttf
  '';

  sddm-theme = pkgs.callPackage ../sddm/valhalla { };
  sddm-preview = sddm-theme.test;

  grub-theme = pkgs.callPackage ./grub-theme.nix { };
}
