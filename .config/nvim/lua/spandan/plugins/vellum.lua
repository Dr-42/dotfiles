-- vellum.nvim — live markdown preview beside the buffer, in the terminal.
-- Renders mermaid/D2 diagrams and KaTeX math as real images (kitty/ghostty
-- graphics protocol), two-way scroll sync, diagram zoom/pan, link following,
-- and PDF/HTML export. Requirements are all met here: nvim 0.12+,
-- termguicolors, node >= 20, kitty, nerd font. lazy runs the renderer's
-- build step (npm ci + a small headless Chrome) on install.
--
-- NOTE: the upstream README example binds <leader>mp, which collides with
-- the mpv toggle in keymaps.lua — <leader>md is used instead.
-- In tmux, images need: set -g allow-passthrough on
return {
	"blackhat-7/vellum.nvim",
	ft = "markdown",
	keys = { { "<leader>md", "<cmd>Vellum<cr>", desc = "Markdown preview" } },
	opts = {},
}
