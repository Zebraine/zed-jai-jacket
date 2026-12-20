self:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.zed-jai-jacket;
in
{
  options.programs.zed-jai-jacket = {
    enable = lib.mkEnableOption "the Nix-built Jai extension for Zed";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      description = "The compiled Zed extension, including its Jai grammar.";
    };
  };
  config = lib.mkIf cfg.enable {
    xdg.dataFile."zed/extensions/installed/jai".source = cfg.package;
  };
}
