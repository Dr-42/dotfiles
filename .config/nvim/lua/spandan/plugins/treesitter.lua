-- nvim-treesitter `main` branch: a minimal installer for tree-sitter parsers
-- plus the query collection. It is a full rewrite of the old master branch
-- and requires Neovim 0.12+, tar/curl, a C compiler, and tree-sitter-cli on
-- PATH. Highlighting itself is native Neovim (vim.treesitter.start); this
-- plugin only supplies parsers and queries.
-- See https://github.com/nvim-treesitter/nvim-treesitter (main branch).
return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false, -- the main branch does not support lazy-loading
	build = ":TSUpdate", -- keep installed parsers in sync with the plugin

	config = function()
		local ts = require("nvim-treesitter")

		local required_parsers = {
			"c",
			"cpp",
			"go",
			"lua",
			"python",
			"rust",
			"typescript",
			"vimdoc",
			"vim",
			"markdown",
			"markdown_inline",
		}

		local installed = ts.get_installed()
		local missing = vim.iter(required_parsers)
			:filter(function(p)
				return not vim.tbl_contains(installed, p)
			end)
			:totable()

		if #missing > 0 then
			ts.install(missing) -- async; parsers compile in the background
		end

		-- Enable highlighting natively. pcall falls back to regex syntax
		-- when no parser exists for the buffer's filetype.
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "*",
			callback = function(args)
				pcall(vim.treesitter.start, args.buf)
			end,
		})
	end,
}
