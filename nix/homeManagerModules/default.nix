{
  config,
  lib,
  pkgs,
  options,
  ...
}: let
  cfg = config.lavi;

  # Filename suffix for the selected variant ("" for the default "lavi",
  # "-ember" for ember, ...). App-facing theme names stay "lavi" so switching
  # variants is a single option flip with no per-app config changes.
  variants = import ../variants.nix;
  sfx = variants.${cfg.variant};

  # Build the lavi-nvim plugin using the same logic as flake.nix
  lavi-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "lavi.nvim";
    version = "0.1.0";
    src = pkgs.lib.cleanSourceWith {
      src = ../..;
      filter = path: type: let
        name = baseNameOf path;
        excluded = [
          "lush_theme"
          "lavi_dev.lua"
          "build.lua"
          "build"
          "contrib"
          "nix"
          "docs"
          "justfile"
          "dprint.json"
          ".gitignore"
          "flake.nix"
          "flake.lock"
        ];
      in
        !(builtins.elem name excluded);
    };
    meta = {
      description = "Lavi - a soft and sweet colorscheme for Neovim";
      homepage = "https://github.com/b0o/lavi.nvim";
      license = pkgs.lib.licenses.mit;
    };
  };
in {
  imports = [
    (lib.mkRenamedOptionModule ["lavi" "dank-material-shell" "enable"] ["lavi" "dux-modular-shell" "enable"])
  ];

  options.lavi = {
    variant = lib.mkOption {
      type = lib.types.enum (builtins.attrNames variants);
      default = "lavi";
      description = ''
        Which lavi variant to use for all enabled apps. Apps keep the theme
        name "lavi"; only the underlying colors change. For Neovim, select the
        colorscheme explicitly (e.g. `:colorscheme lavi-deep`).
      '';
    };

    alacritty.enable = lib.mkEnableOption "Lavi theme for Alacritty";
    bat.enable = lib.mkEnableOption "Lavi theme for bat (TextMate)";
    bottom.enable = lib.mkEnableOption "Lavi theme for Bottom";
    btop.enable = lib.mkEnableOption "Lavi theme for Btop";
    clipse.enable = lib.mkEnableOption "Lavi theme for Clipse";
    dux-modular-shell.enable = lib.mkEnableOption "Lavi theme for Dux Modular Shell";
    foot.enable = lib.mkEnableOption "Lavi theme for Foot";
    ghostty.enable = lib.mkEnableOption "Lavi theme for Ghostty";
    kitty.enable = lib.mkEnableOption "Lavi theme for Kitty";
    opencode.enable = lib.mkEnableOption "Lavi theme for Opencode";
    pi.enable = lib.mkEnableOption "Lavi theme for Pi";
    vencord.enable = lib.mkEnableOption "Lavi theme for Vencord in the Discord desktop app";
    vesktop.enable = lib.mkEnableOption "Lavi theme for Vesktop";
    wezterm.enable = lib.mkEnableOption "Lavi theme for Wezterm";
    zellij.enable = lib.mkEnableOption "Lavi theme for Zellij";

    themes = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule ({
        name,
        config,
        ...
      }: {
        options = {
          generator = lib.mkOption {
            type = lib.types.path;
            example = lib.literalExpression "./my-app.lua";
            description = "Lua file returning the theme's generator function.";
          };
          variant = lib.mkOption {
            type = lib.types.enum (builtins.attrNames variants);
            default = cfg.variant;
            defaultText = lib.literalExpression "config.lavi.variant";
            description = "Which variant `file` is.";
          };
          opts = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = {};
            description = "Options passed to the generator as `lavi.opts`.";
          };
          package = lib.mkOption {
            type = lib.types.package;
            readOnly = true;
            description = "The built theme, with a file for every variant.";
          };
          file = lib.mkOption {
            type = lib.types.str;
            readOnly = true;
            description = "Path of the theme file for `variant`.";
          };
          files = lib.mkOption {
            type = lib.types.attrsOf lib.types.str;
            readOnly = true;
            description = "Path of the theme file for each variant.";
          };
        };
        config = {
          package = import ../mk-theme.nix {
            inherit pkgs name;
            inherit (config) generator opts;
          };
          inherit (config.package) files;
          file = config.files.${config.variant};
        };
      }));
      default = {};
      example = lib.literalExpression "{ my-app.generator = ./my-app.lua; }";
      description = ''
        Custom themes built from your own generators. This only builds them;
        use `config.lavi.themes.<name>.file` to install one.
      '';
    };

    neovim = {
      enable = lib.mkEnableOption "Lavi colorscheme for Neovim";
      package = lib.mkOption {
        type = lib.types.package;
        default = lavi-nvim;
        defaultText = lib.literalExpression "lavi-nvim";
        description = "The lavi.nvim package to use.";
      };
    };
  };

  config = lib.mkMerge [
    # Alacritty - merge colors into settings
    (lib.mkIf cfg.alacritty.enable {
      programs.alacritty.settings = import (../themes + "/alacritty${sfx}.nix");
    })

    # Bat - install TextMate theme for bat
    (lib.mkIf cfg.bat.enable {
      programs.bat = {
        config.theme = "lavi";
        themes.lavi.src = ../../contrib/textmate + "/lavi${sfx}.tmTheme";
      };
    })

    # Btop - file-based theme, write file and set color_theme
    (lib.mkIf cfg.btop.enable {
      programs.btop.settings.color_theme = "lavi";
      xdg.configFile."btop/themes/lavi.theme".source = ../../contrib/btop + "/lavi${sfx}.theme";
    })

    # Clipse - merge theme settings
    (lib.mkIf cfg.clipse.enable {
      services.clipse.theme = import (../themes + "/clipse${sfx}.nix");
    })

    # Dux Modular Shell - writes theme file and configures custom theme in settings
    # Requires DMS home-manager module: github:duxlabs-dev/dux-shell#homeModules.dank-material-shell
    # (which kept the project's former name, Dank Material Shell)
    (lib.mkIf cfg.dux-modular-shell.enable (
      {
        xdg.configFile."dms/themes/lavi.json".source =
          ../../contrib/dux-modular-shell + "/lavi${sfx}.json";
      }
      // lib.optionalAttrs (options ? programs.dank-material-shell) {
        programs.dank-material-shell.settings = {
          currentThemeName = "custom";
          customThemeFile = "${config.xdg.configHome}/dms/themes/lavi.json";
        };
      }
    ))

    # Foot - merge settings
    (lib.mkIf cfg.foot.enable {
      programs.foot.settings = import (../themes + "/foot${sfx}.nix");
    })

    # Ghostty - uses themes attrset
    (lib.mkIf cfg.ghostty.enable {
      programs.ghostty.themes.lavi = import (../themes + "/ghostty${sfx}.nix");
    })

    # Kitty - extraConfig with raw content
    (lib.mkIf cfg.kitty.enable {
      programs.kitty.extraConfig = builtins.readFile (../../contrib/kitty + "/lavi${sfx}.conf");
    })

    # Neovim - add plugin to programs.neovim.plugins
    (lib.mkIf cfg.neovim.enable {
      programs.neovim.plugins = [cfg.neovim.package];
    })

    # Bottom - merge settings (styles section)
    (lib.mkIf cfg.bottom.enable {
      programs.bottom.settings = import (../themes + "/bottom${sfx}.nix");
    })

    # Vencord - install the theme file; enable it in Discord's Vencord settings
    (lib.mkIf cfg.vencord.enable {
      home.file."${
        if pkgs.stdenv.hostPlatform.isDarwin
        then "Library/Application Support"
        else config.xdg.configHome
      }/Vencord/themes/lavi.theme.css".source =
        ../../contrib/vencord + "/lavi${sfx}.theme.css";
    })

    # Vesktop - same theme, through its home-manager module
    (lib.mkIf cfg.vesktop.enable {
      programs.vesktop.vencord.themes.lavi = ../../contrib/vencord + "/lavi${sfx}.theme.css";
    })

    # Wezterm - extraConfig with color scheme reference
    # Note: Wezterm uses Lua config, so we write the theme file and reference it
    (lib.mkIf cfg.wezterm.enable {
      xdg.configFile."wezterm/colors/lavi.toml".source = ../../contrib/wezterm + "/lavi${sfx}.toml";
    })

    # Opencode - themes (expects attrset, converted to JSON)
    (lib.mkIf cfg.opencode.enable {
      programs.opencode.themes.lavi = builtins.fromJSON (
        builtins.readFile (../../contrib/opencode + "/lavi${sfx}.json")
      );
    })

    # Pi - install theme file for pi discovery
    (lib.mkIf cfg.pi.enable {
      home.file.".pi/agent/themes/lavi.json".source = ../../contrib/pi + "/lavi${sfx}.json";
    })

    # Zellij - themes (expects KDL string)
    (lib.mkIf cfg.zellij.enable {
      programs.zellij.themes.lavi = builtins.readFile (../../contrib/zellij + "/lavi${sfx}.kdl");
    })
  ];
}
