# Dr-42's dotfiles

Linux dotfiles: Neovim, zsh, Hyprland, Kitty, eww, waybar, Helix,
systemd services, Kvantum themes, and the NixOS system configuration.

## Layout

| Path | What |
|---|---|
| `.config/nvim` | Neovim config — **requires Neovim 0.12+**, see its [README](.config/nvim/README.md) |
| `.config/helix` | Helix editor config + themes |
| `.config/hypr` | Hyprland, hypridle, modular keybinds (`hyprmain_src/`) |
| `.config/kitty` | Kitty terminal |
| `.config/eww` | eww bar + widgets; the script layer is [eww-ctl][eww-ctl] (Rust) |
| `.config/end-rs` | [end-rs][end-rs] notification daemon config (feeds the eww notification widgets) |
| `.config/waybar` | waybar config (alternate bar) |
| `.config/alacritty`, `.config/wezterm` | other terminal configs |
| `.config/dunst`, `.config/wofi`, `.config/mpv`, `.config/starship.toml`, … | the rest |
| `.zshrc` | zsh configuration |
| `etc/nixos/configuration.nix` | full NixOS system config (home-manager owns neovim) |
| `services/` | systemd units: `arch-update`, `flatpak-update` (system), `automusic`, `kblight` |
| `scripts/` | `random_wall.sh` (hyprpaper), `waybar_toggle.sh` |
| `kvantum_theme/` | Kvantum themes |
| `Wallpapers/`, `Wallpapers_Alt/` | wallpaper collections (excluded from stow) |

## Installing

The `.config/` tree and `.zshrc` are laid out for [GNU stow][stow]:

```sh
git clone https://github.com/Dr-42/dotfiles ~/dotfiles
cd ~/dotfiles
stow .
```

`.stow-local-ignore` keeps `scripts/`, `services/`, `kvantum_theme/`, and
the wallpaper directories out of the stow — install those manually
(systemd units go to `/etc/systemd/system/` or `~/.config/systemd/user/`,
scripts to `~/.local/bin/`).

[stow]: https://www.gnu.org/software/stow/

## Neovim

Entry point is `init.lua` → `lua/spandan/`. lazy.nvim bootstraps itself on
first launch; `lazy-lock.json` pins every plugin to a commit verified
against Neovim 0.12.7. Restore exact versions with `:Lazy restore`.

Requirements beyond nvim itself: a C compiler, `tar`, `curl`, and
[tree-sitter-cli][ts-cli] for parser builds. Full details in the
[nvim README](.config/nvim/README.md).

[ts-cli]: https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md

## NixOS

`etc/nixos/configuration.nix` is the system configuration for my NixOS
machine (NVIDIA prime, Plasma/sddm, pipewire + wireplumber tuning,
steam/sunshine, home-manager for the user environment).

**It is not stowed** (stow targets `$HOME`; `/etc/nixos` is managed
manually). The repo copy is the source of truth — the live workflow is:

1. Edit the repo copy, or `nixedit` (`sudoedit /etc/nixos/configuration.nix`)
   for quick live changes, then sync back.
2. `nixup` (`sudo nixos-rebuild switch`) to apply.

`hardware-configuration.nix` stays machine-local and is intentionally not
in this repo. `system.stateVersion` is kept at the install version (26.05)
on purpose — bumping it opts into new-release defaults. The config is
verified compatible with NixOS 26.11 "Zokor" (no release-note breaking
change applies to it).

[eww-ctl]: https://github.com/Dr-42/eww-ctl
