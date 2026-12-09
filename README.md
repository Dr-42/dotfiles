# Dr-42's dotfiles

Linux dotfiles: Neovim, zsh, Hyprland, Kitty, eww, waybar, Helix,
systemd services, Kvantum themes, and the NixOS system configuration.
Used on both **Arch Linux** and **NixOS** — `.zshrc` guards the
OS-specific bits, and the setup below splits where they diverge.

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
| `.zshrc` | zsh configuration (Arch + NixOS aware) |
| `etc/nixos/configuration.nix` | full NixOS system config (home-manager owns neovim) |
| `services/` | systemd units: `arch-update`, `flatpak-update` (system), `automusic`, `kblight` |
| `scripts/` | `random_wall.sh` (hyprpaper), `waybar_toggle.sh` |
| `kvantum_theme/` | Kvantum themes |
| `Wallpapers/`, `Wallpapers_Alt/` | wallpaper collections (excluded from stow) |

## Setup

### 1. Clone and stow (both OSes)

```sh
git clone https://github.com/Dr-42/dotfiles ~/dotfiles
cd ~/dotfiles
stow .
```

The `.config/` tree and `.zshrc` are laid out for [GNU stow][stow].
`.stow-local-ignore` keeps `etc/`, `scripts/`, `services/`,
`kvantum_theme/`, and the wallpaper directories out of the stow:

- `etc/nixos/configuration.nix` — managed manually on NixOS (see below)
- `scripts/`, `services/` — install manually (scripts → `~/.local/bin/`,
  systemd units → `/etc/systemd/system/` or `~/.config/systemd/user/`)

[stow]: https://www.gnu.org/software/stow/

### 2. Packages

#### Arch Linux

```sh
sudo pacman -S --needed base-devel git zsh starship eza fastfetch \
  neovim tree-sitter ripgrep fd github-cli lazygit \
  zsh-autosuggestions zsh-syntax-highlighting \
  hyprland hyprlock hypridle xdg-desktop-portal-hyprland \
  wofi dunst kitty mpv \
  pipewire pipewire-alsa pipewire-pulse wireplumber \
  brightnessctl pavucontrol at \
  hyprshot blueman networkmanager udiskie kdeconnect \
  zoxide fzf btop tmux jq rust
# AUR:
yay -S eww kando
```

Notes:

- `tree-sitter` + `base-devel` (gcc/make) are needed for the nvim
  treesitter parsers; `rust` (or rustup) for parinfer-rust and the Rust
  tools below.
- The hourly gong is scheduled through `at` — enable it:
  `sudo systemctl enable --now atd`.
- Enable whatever session services you use (NetworkManager, bluetooth,
  kdeconnectd) — the hyprland autostart expects `nm-applet`,
  `blueman-applet`, and `kdeconnectd` to exist.

#### NixOS

Nothing to install by hand beyond the Rust tools below: the whole system
is defined by `etc/nixos/configuration.nix` (`environment.systemPackages`
+ home-manager). See the [NixOS](#nixos) section for applying it.

### 3. Rust tools (both OSes)

The bar, notifications, image viewing, and volume OSD are driven by small
Rust tools from my repos. The dotfiles reference them at
`~/.cargo/bin/`, so build them with cargo:

```sh
cargo install --git https://github.com/Dr-42/eww-ctl   # bar script layer (all eww polls)
cargo install --git https://github.com/Dr-42/end-rs    # notification daemon (hyprland autostart)
cargo install --git https://github.com/Dr-42/imeye-rs  # image viewer (desktop entry, %f)
cargo install --git https://github.com/Dr-42/evd       # volume OSD (~/.local/bin/evd in autostart)
```

`eww-ctl getimage` also drives the wallpaper theming: it picks a random
image from `~/dotfiles/Wallpapers`, extracts a palette, and pushes the
eww + wofi CSS.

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

(`nixedit`/`nixup` are only defined by `.zshrc` where `nixos-rebuild`
exists.)

`hardware-configuration.nix` stays machine-local and is intentionally not
in this repo. `system.stateVersion` is kept at the install version (26.05)
on purpose — bumping it opts into new-release defaults. The config is
module-evaluation verified on both NixOS 26.05 "Yarara" and 26.11
"Zokor" (nixpkgs + home-manager), so it builds on the current system and
after a channel move to 26.11.

[eww-ctl]: https://github.com/Dr-42/eww-ctl
[end-rs]: https://github.com/Dr-42/end-rs
