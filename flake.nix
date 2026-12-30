{
  description = "VA-11 HALL-A desktop and themes for NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      forLinux = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      nixosModules.default = import ./nix/nixos.nix;
      homeManagerModules.default = import ./nix/home.nix;

      packages = forLinux (system: import ./nix/packages.nix nixpkgs.legacyPackages.${system});
      formatter = forLinux (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
