-- lean.nvim — Lean 4 support: infoview (persistent goal/tactic state),
-- unicode abbreviations, user commands (:LeanGoal, :LeanInfoviewToggle,
-- :LeanRestartFile, ...), sign-column progress, and :Telescope loogle
-- when telescope is present. Loads lazily on *.lean files.
--
-- Requires the lean toolchain on PATH — elan shims live in ~/.elan/bin
-- (added to PATH in .zshrc). Kitty graphics protocol renders infoview
-- images; SVG needs resvg (optional: cargo install resvg).
--
-- Configured through vim.g.lean_config in init (runs before load);
-- full option list: https://github.com/Julian/lean.nvim/wiki
return {
	"Julian/lean.nvim",
	event = { "BufReadPre *.lean", "BufNewFile *.lean" },
	dependencies = {
		"nvim-telescope/telescope.nvim", -- Lean-specific pickers (:Telescope loogle)
	},
	init = function()
		---@type lean.Config
		vim.g.lean_config = {
			mappings = true,
		}
	end,
}
