-- Each module below returns one or more lazy.nvim plugin specs.
-- Disabled extras (copilot, hardtime, ollama-copilot) can be re-enabled by
-- uncommenting their require() line.
return {
	require("spandan.plugins.image-nvim"),
	require("spandan.plugins.mini"),
	require("spandan.plugins.colorschemes"),
	require("spandan.plugins.nvimtree"),
	-- require("spandan.plugins.copilot"),
	require("spandan.plugins.lspaddons"),
	require("spandan.plugins.dap"),
	require("spandan.plugins.fidget"),
	require("spandan.plugins.git"),
	require("spandan.plugins.noice"),
	require("spandan.plugins.telescope"),
	require("spandan.plugins.treesitter"),
	require("spandan.plugins.visual"),
	require("spandan.plugins.whichkey"),
	require("spandan.plugins.oil"),
	require("spandan.plugins.mpv"),
	require("spandan.plugins.render-md"),
	require("spandan.plugins.games"),
	require("spandan.plugins.project-manager"),
	require("spandan.plugins.qol"),
	-- require("spandan.plugins.hardtime"),
	-- require("spandan.plugins.ollama-copilot"),
	require("spandan.plugins.parinfer"),
	require("spandan.plugins.lean"),
}
