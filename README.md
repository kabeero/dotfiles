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
sudo -H nix run nix-darwin/master#darwin-rebuild -- switch --flake ./nix#venturus
# afterwards:
sudo -H darwin-rebuild switch --flake ./nix#venturus

# Update flake inputs
nix flake update --flake ./nix
```

On macOS, Determinate Nix owns `/etc/nix/nix.conf` (`nix.enable = false` in `nix/system/darwin.nix`), so add the Numtide binary cache for `llm-agents.nix` to `/etc/nix/nix.custom.conf`:

```ini
extra-substituters = https://cache.numtide.com
extra-trusted-public-keys = niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
```

### Agent skills

`dot_agents/dot_skill-lock.json` is the global [`skills`](https://github.com/vercel-labs/skills) lockfile. chezmoi deploys it to `~/.agents/.skill-lock.json`. To reinstall everything it lists into `~/.agents/skills`:

```sh
chezmoi apply                        # put the lockfile in place
npx skills check -g                  # optional: list missing or outdated skills
npx skills update -g -y              # reinstall missing skills and update the rest
```

`npx skills install` won't work for this. It only restores a project-level `skills-lock.json`, not the global lock. `update -g` installs the latest upstream version of each skill, not the commit recorded in the lock.

### Rclone (`gsync`)

`gsync` is a wrapper around `rclone bisync`, installed on all Nix hosts (`nix/home/tools/gsync`). It needs two things on a new machine: the filters deployed by chezmoi, and an rclone remote.

`~/.config/rclone/rclone.conf` is intentionally excluded from chezmoi because it holds live OAuth tokens, so create the remote once per machine. Use your own Google OAuth client ID and secret (kept in a password manager, never in this repo), since rclone's shared client ID is rate limited. See [rclone's guide](https://rclone.org/drive/#making-your-own-client-id) to create one.

```fish
# Deploy the shared filters
chezmoi apply ~/.config/rclone/filters

# Prompt for the OAuth client, keeping the values out of shell history (fish syntax)
read -s -P 'client_id: ' client_id
read -s -P 'client_secret: ' client_secret

# Authenticate Google Drive (opens browser OAuth flow)
rclone config create gdrive drive client_id=$client_id client_secret=$client_secret >/dev/null
set -e client_id client_secret

# Initial two-way sync for a folder pair
gsync <local-dir> gdrive:<remote-dir> --resync

# Subsequent syncs
gsync <local-dir> gdrive:<remote-dir>
```

## License

Licensed under the [MIT License](LICENSE). Vendored third-party plugins and templates retain their respective licenses.
