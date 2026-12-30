{
  description = "Junkyard Apocalypse (2004), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        junkyard-apocalypse = pkgs.callPackage ./package.nix { };
        default = junkyard-apocalypse;
      });

      overlays.default = final: _prev: {
        junkyard-apocalypse = final.callPackage ./package.nix { };
      };

      # programs.junkyard-apocalypse.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./junkyard-apocalypse} ${./make-zip}
          touch $out
        '';
      });
    };
}
