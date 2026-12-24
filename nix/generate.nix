# The lavi-generate command: runs a standalone theme generator.
{pkgs}: let
  inherit (pkgs) lib;
  lush-nvim = import ./lush-nvim.nix {inherit pkgs;};
  # Only what generators run, so other changes don't rebuild custom themes.
  source = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [../lua/lush_theme ../scripts/generate.lua];
  };
in
  pkgs.writeShellScriptBin "lavi-generate" ''
    exec ${lib.getExe pkgs.neovim-unwrapped} --clean \
      --cmd 'set rtp^=${lush-nvim},${source}' \
      -l ${source}/scripts/generate.lua "$@"
  ''
