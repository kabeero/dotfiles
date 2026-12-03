# dotfiles

Personal configuration files and NixOS system definitions for Linux and macOS, managed with [chezmoi](https://www.chezmoi.io/) and [Nix flakes](https://nixos.org/).

## Layout

| Path | Purpose |
| --- | --- |
| `dot_config/`, `dot_*` | Dotfiles managed by chezmoi (OS-guarded via `.chezmoiignore.tmpl` for `darwin` and `linux`) |
| `nix/` | NixOS flake (`machines/` for `fluo`, `navi`, `nebula`; shared `system/` & `home/` modules with Stylix + Home Manager) |
| `home-manager/` | Standalone Home Manager flake |
| `nixpkgs/` | Custom Nix packages (e.g. `hypr-i3-move`) |
| `tools/` | Non-chezmoi helper configs (macOS sudoers/text substitutions, `mise`, Obsidian, Vimium, etc.) |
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

### NixOS

```sh
# Rebuild and switch for a host (fluo, navi, nebula)
sudo nixos-rebuild switch --flake ./nix#<host>

# Update flake inputs
nix flake update --flake ./nix
```

## License

Licensed under the [MIT License](LICENSE). Vendored third-party plugins and templates retain their respective licenses.
