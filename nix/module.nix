# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.junkyard-apocalypse;
in
{
  options.programs.junkyard-apocalypse = {
    enable = lib.mkEnableOption "Junkyard Apocalypse (2004), with Wine. The game itself is added afterwards, with `junkyard-apocalypse install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/JunkyardApocalypse";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/junkyard-apocalypse.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.junkyard-apocalypse) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
