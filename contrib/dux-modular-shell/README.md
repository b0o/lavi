# Lavi for Dux Modular Shell

![Dux Modular Shell screenshot](https://github.com/user-attachments/assets/110fe437-85ce-4c5d-bf07-0af2c072630e)

<a href="https://github.com/duxlabs-dev/dux-shell">Dux Modular Shell</a>: Desktop shell for wayland compositors

## Installation

1. Copy [`lavi.json`](./lavi.json) to `~/.config/dms/themes/lavi.json`
2. In Settings → Theme & Colors, select **Custom** and set the theme file path to the copied file
3. Alternatively, set `"currentThemeName": "custom"` and `"customThemeFile": "/path/to/lavi.json"` in `~/.config/dms/settings.json`

**Nix/Home-Manager:**

Requires the [DMS home-manager module](https://github.com/duxlabs-dev/dux-shell) from the DMS flake:

```nix
# flake.nix inputs:
inputs.dms.url = "github:duxlabs-dev/dux-shell/stable";

# home-manager config:
imports = [
  inputs.dms.homeModules.dank-material-shell
  inputs.lavi.homeManagerModules.lavi
];

lavi.dux-modular-shell.enable = true;
```

This writes the theme file to `~/.config/dms/themes/lavi.json` and sets `programs.dank-material-shell.settings` to use it as the active custom theme.

---

Part of [Lavi](https://github.com/b0o/lavi), a soft and sweet colorscheme.
