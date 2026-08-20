return {
	"Dr-42/synergy", -- self; no remote fetch needed at runtime
	priority = 1000,
	config = function()
		-- Filetype is also set in settings.lua; keep it here for self-containment.
		vim.filetype.add({
			extension = {
				syn = "syn",
			},
		})

		-- Neovim 0.11+ native LSP config.
		vim.lsp.config.synovium = {
			cmd = { "synergyc", "lsp" },
			filetypes = { "syn" },
			root_markers = { ".git", "main.syn", "flake.nix" },
		}

		vim.api.nvim_create_autocmd("FileType", {
			pattern = "syn",
			callback = function(args)
				vim.bo[args.buf].syntax = "syn"
			end,
		})

		vim.lsp.enable("syn")
	end,
}
