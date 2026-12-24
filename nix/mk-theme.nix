# Builds a standalone theme generator for every variant.
#
#   mkTheme {
#     inherit pkgs;
#     name = "my-app";
#     generator = ./my-app.lua;
#     opts = {};  # optional: passed to the generator as lavi.opts
#   }
#
# The package holds one file per variant (lavi.json, lavi-deep.json, ...).
# `.files.<variant>` is the path of each.
{
  pkgs,
  name,
  generator,
  opts ? {},
}: let
  variants = import ./variants.nix;
  lavi-generate = import ./generate.nix {inherit pkgs;};
  package =
    pkgs.runCommand "lavi-theme-${name}" {
      nativeBuildInputs = [lavi-generate];
      optsJson = builtins.toJSON opts;
      passAsFile = ["optsJson"];
      passthru.files = builtins.mapAttrs (variant: _: "${package}/variants/${variant}") variants;
    } ''
      export HOME=$(mktemp -d)
      LAVI_VARIANT_LINKS=1 lavi-generate ${generator} --all --opts "$(cat "$optsJsonPath")" --out $out
    '';
in
  package
