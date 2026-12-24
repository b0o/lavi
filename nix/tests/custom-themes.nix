# Builds the example through both entry points, and checks that the variant
# lists in Lua and Nix agree.
{
  pkgs,
  self,
}: let
  inherit (pkgs) lib;
  generator = ../../examples/custom-theme.lua;
  theme = self.lib.mkTheme {
    inherit pkgs generator;
    name = "example";
    opts.name = "It's \"mine\"";
  };
  module = lib.evalModules {
    modules = [
      self.homeManagerModules.lavi
      {
        # Stands in for the Home Manager options the module writes to.
        options = lib.genAttrs ["home" "programs" "services" "xdg"] (_:
          lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = {};
          });
        config._module.args = {inherit pkgs;};
        config.lavi = {
          variant = "deep";
          themes.example = {inherit generator;};
          themes.ember = {
            inherit generator;
            variant = "deep-ember";
          };
        };
      }
    ];
  };
  inherit (module.config.lavi) themes;
in
  pkgs.runCommand "lavi-custom-themes-check" {} ''
    grep -qx "name = It's \"mine\"" ${theme}/lavi.conf
    grep -qx 'name = Lavi Deep' ${themes.example.file}
    grep -qx 'name = Lavi Deep Ember' ${themes.ember.file}
    grep -qix 'accent = ${self.lib.variants.deep-ember.roles.accent}' ${themes.ember.file}
    test "$(ls ${theme}/variants | sort | tr '\n' ' ')" = "${lib.concatStringsSep " " (builtins.attrNames (import ../variants.nix))} "
    touch $out
  ''
