# dotfiles

Personal configuration files and NixOS system definitions for Linux and macOS, managed with [chezmoi](https://www.chezmoi.io/) and [Nix flakes](https://nixos.org/).

## Layout

| Path | Purpose |
| --- | --- |
| `dot_config/`, `dot_*` | Dotfiles managed by chezmoi (OS-guarded via `.chezmoiignore.tmpl` for `darwin` and `linux`) |
| `nix/` | Nix flake: NixOS (`fluo`, `navi`, `nebula`) and nix-darwin (`venturus`) in `machines/`; shared `system/` & `home/` modules with Stylix + Home Manager; custom packages in `pkgs/`, e.g. `hypr-i3-move` |
| `tools/` | Non-chezmoi helper configs (macOS sudoers/text substitutions, Obsidian, Vimium, etc.) |
| `_legacy/` | Archived older configs |

## Stack

- **Shell & CLI:** `fish`, `starship`, `mise`, `git` (`delta`), `yazi`, `tmux`, `zellij`
- **Terminal & Editors:** `kitty`, `neovim`, `zed`, `opencode`
- **Linux (NixOS):** Hyprland (`hy3`, `hyprlock`, `kanshi`, `awww`), SDDM, PipeWire, Stylix
- **macOS:** `yabai` + `skhd` / `aerospace`, `sketchybar`, `karabiner`

## Usage

### Dotfiles (chezmoi)

```sh
# Bootstrap a new machine
chezmoi init --apply kabeero

# Preview and apply changes from a local clone
chezmoi diff
chezmoi apply
```

### NixOS / nix-darwin

```sh
# Rebuild and switch for a host (fluo, navi, nebula)
sudo nixos-rebuild switch --flake ./nix#<host>

# macOS (nix-darwin + home-manager), host: venturus
# first run, with Determinate Nix installed:
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ./nix#venturus
# afterwards:
sudo darwin-rebuild switch --flake ./nix#venturus

# Update flake inputs
nix flake update --flake ./nix
```

## License

Licensed under the [MIT License](LICENSE). Vendored third-party plugins and templates retain their respective licenses.
