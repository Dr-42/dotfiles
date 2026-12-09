# nvim config

Lazy-loaded config under `lua/spandan/`, entry point `init.lua`.

## Requirements

- **Neovim 0.12+** (the treesitter `main` branch and the native
  `vim.lsp.config`/`vim.lsp.enable` API both target 0.12; older versions
  are not supported)
- A C compiler, `tar`, `curl`, and [tree-sitter-cli][ts-cli] on `PATH`
  (needed to build tree-sitter parsers)
- A Nerd Font
- Optional, depending on what you use: `mpv`, `pandoc` + a Zotero CSL setup,
  `cargo` (parinfer-rust), `make` (telescope-fzf-native)
- For `.lean` files: the Lean 4 toolchain via [elan](https://github.com/leanprover/elan)
  (`lean`/`lake` on PATH — `.zshrc` adds `~/.elan/bin`); lean.nvim lazy-loads
  on `*.lean` and brings the infoview, abbreviations, and `:Telescope loogle`
- For markdown previews (`<leader>md`): vellum.nvim renders mermaid/D2 and
  math as images — needs Node.js ≥ 20 and a kitty/ghostty terminal; lazy
  builds its diagram renderer (npm ci + headless Chrome) on install
- `chafa` (system package) for telescope's in-terminal image previews

[ts-cli]: https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md

## Layout

```
init.lua                  -> require("spandan")
lua/spandan/
  init.lua                boot order: lazystrap -> settings -> plugins -> keymaps
  lazystrap.lua           bootstraps lazy.nvim
  settings.lua            options + filetype detection
  keymaps.lua             all keymaps
  terminal.lua            floating terminal (<leader>tl)
  theme.lua               colorscheme (rose-pine)
  lazyui.lua              lazy.nvim UI icons
  plugins/                one file per plugin group; plugins/init.lua lists them
```

Disabled extras (copilot, hardtime, ollama-copilot) stay in `plugins/` and
can be re-enabled by uncommenting their `require()` in `plugins/init.lua`.

## First run

```sh
nvim            # lazy.nvim bootstraps itself, then installs all plugins
```

`lazy-lock.json` pins every plugin to a commit verified against Neovim
0.12.7. Restore exact versions with `:Lazy restore`.

## Notes

- `.syn` files use the bundled legacy syntax file (`syntax/syn.vim`).
  There is no LSP or tree-sitter parser for Synergy yet; `synergyc`
  currently has no `lsp` subcommand.
- Formatting is handled by conform.nvim (see `plugins/lspaddons.lua`);
  LSP servers are managed through mason + the native `vim.lsp.config` API.
