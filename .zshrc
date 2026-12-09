# zshrc — shared by Arch Linux and NixOS.
# OS-specific bits are guarded: NixOS wires zsh plugins and paths
# system-wide via programs.zsh; Arch gets them from pacman/AUR.

# Clear screen on start
clear
command -v fastfetch >/dev/null 2>&1 && fastfetch

# Shell Options
setopt CORRECT
setopt appendhistory

# Environment Variables
export MANPAGER="nvim +Man!"
export LS_COLORS="$LS_COLORS:ow=1;34:tw=1;34:"
export EDITOR="nvim"

# Aliases

# - Neovim
alias vim='nvim'

# - NixOS Management (only defined where nixos-rebuild exists)
if command -v nixos-rebuild >/dev/null 2>&1; then
  alias nixedit='sudoedit /etc/nixos/configuration.nix'
  alias nixup='sudo nixos-rebuild switch'
fi

# - Eza as ls replacement
alias ls='eza --icons --group-directories-first'

# Initialize starship (if installed)
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# PATH configuration
# Keep these for your local/rust/cargo tools
export PATH="$PATH:${HOME}/.local/bin"
export INCLUDE="$INCLUDE:${HOME}/.local/include"
export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:${HOME}/.local/lib"
export PATH="$PATH:${HOME}/.cargo/bin"
export PATH="$PATH:${HOME}/.elan/bin" # lean toolchain shims (lean.nvim)

# PNPM Configuration
export PNPM_HOME="${HOME}/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# History Configuration
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

# Keybindings
bindkey '\e[H'  beginning-of-line
bindkey '\e[F'  end-of-line
bindkey '\e[3~' delete-char

# zsh plugins — NixOS sources these system-wide via programs.zsh
# (autosuggestions + syntax highlighting); on Arch, pacman installs them
# under /usr/share/zsh/plugins and they must be sourced here. Syntax
# highlighting goes last.
for _plug in \
  /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [[ -r "$_plug" ]] && source "$_plug"
done
unset _plug

# Neo Agentic Shell Bridge
neo() {
  [ -f tools.json ] || cp "$HOME/.local/share/neo-bridge-tools.json" tools.json
  neo-bridge
}
