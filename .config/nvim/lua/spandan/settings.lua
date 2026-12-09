-- Disable Netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Remap leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Enable nerd font
vim.g.have_nerd_font = true

-- Make all files create with unix line endings
vim.o.fileformat = "unix"
vim.o.fileformats = "unix,dos"

-- Filetype detection.
-- vim.filetype.add() is the modern form: rules are consulted once during
-- detection (and take priority over the built-in table) instead of firing
-- autocmds on every BufEnter/BufWinEnter.
vim.filetype.add({
	extension = {
		glsl = "glsl",
		vert = "glsl",
		frag = "glsl",
		geom = "glsl",
		comp = "glsl",
		s = "nasm",
		asm = "nasm",
		ll = "llvm",
		lalrpop = "lalrpop",
		h = "c",
		syn = "syn",
		hypr = "hyprlang",
		service = "systemd",
		timer = "systemd",
		socket = "systemd",
		target = "systemd",
		swap = "systemd",
		automount = "systemd",
	},
	pattern = {
		-- .conf files under any hypr/ directory (e.g. ~/.config/hypr/*.conf)
		[".*/hypr/.*%.conf"] = "hyprlang",
	},
})

-- .syn buffers use the bundled legacy syntax file (syntax/syn.vim).
vim.api.nvim_create_autocmd("FileType", {
	pattern = "syn",
	callback = function(args)
		vim.bo[args.buf].syntax = "syn"
	end,
})

-- Make line numbers with relative line numbers
vim.opt.number = true -- Line numbers
vim.opt.relativenumber = true -- Relative line numbers

vim.opt.cursorline = true -- Highlight current line
vim.opt.wrap = true -- Wrap long lines
vim.opt.scrolloff = 10 -- Keep 10 lines above/below cursor
vim.opt.sidescrolloff = 8 -- Keep 8 columns left/right of cursor

-- Indentation
vim.opt.tabstop = 4 -- Tab width
vim.opt.shiftwidth = 4 -- Indent width
vim.opt.softtabstop = 4 -- Soft tab stop
vim.opt.expandtab = true -- Use spaces instead of tabs
vim.opt.smartindent = true -- Smart auto-indenting
vim.opt.autoindent = true -- Copy indent from current line

-- Search settings
vim.opt.ignorecase = true -- Case insensitive search
vim.opt.smartcase = true -- Case sensitive if uppercase in search
vim.opt.hlsearch = true -- Highlight search results
vim.opt.incsearch = true -- Show matches as you type

vim.opt.colorcolumn = "100" -- Show column at 100 characters
vim.opt.showmatch = true -- Highlight matching brackets
vim.opt.matchtime = 2 -- How long to show matching bracket

-- File handling
vim.opt.backup = false -- Don't create backup files
vim.opt.writebackup = false -- Don't create backup before writing
vim.opt.swapfile = false -- Don't create swap files

-- Persistent undo configuration
local undodir = vim.fn.expand("~/.vim/undodir")
if vim.fn.isdirectory(undodir) == 0 then
	vim.fn.mkdir(undodir, "p") -- Automatically create the directory if it doesn't exist
end
vim.opt.undodir = undodir -- Undo directory
vim.opt.undofile = true -- Persistent undo for every file edited

vim.opt.updatetime = 250 -- Faster completion (consolidated to 250)
vim.opt.ttimeoutlen = 0 -- Key code timeout
vim.opt.autowrite = true -- Auto-save before :next/:edit/etc.
-- (timeoutlen is owned by which-key.lua)

-- Autoreload files changed outside vim
vim.opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	pattern = "*",
	callback = function()
		-- Ensure we only checktime for actual files to avoid errors in prompt/terminal buffers
		if vim.api.nvim_buf_get_name(0) ~= "" then
			vim.cmd("checktime")
		end
	end,
})

-- Behavior settings
vim.opt.hidden = true -- Allow hidden buffers
vim.opt.errorbells = false -- No error bells
vim.opt.backspace = "indent,eol,start" -- Better backspace behavior
vim.opt.autochdir = false -- Don't auto change directory
vim.opt.iskeyword:append("-") -- Treat dash as part of word
vim.opt.path:append("**") -- include subdirectories in search
vim.opt.selection = "exclusive" -- Selection behavior
vim.opt.mouse = "a" -- Enable mouse support
vim.opt.modifiable = true -- Allow buffer modifications

-- Split behavior
vim.opt.splitbelow = true -- Horizontal splits go below
vim.opt.splitright = true -- Vertical splits go right

vim.opt.encoding = "UTF-8" -- Set encoding

-- Set width of number columns
vim.o.numberwidth = 2
vim.o.signcolumn = "auto"

-- Enable break indent
vim.o.breakindent = true

-- Set colorscheme
vim.o.termguicolors = true

-- Set completeopt to have a better completion experience
vim.o.completeopt = "menuone,noselect"

-- Set shell to pwsh on windows
if vim.fn.has("win32") == 1 then
	vim.o.shell = "pwsh -NoLogo"
	vim.o.shellcmdflag = "-NoProfile -command"
	vim.o.shellquote = '"'
	vim.o.shellxquote = ""
end

-- Set foldmethod to indent
vim.o.foldmethod = "indent"
-- Set foldlevelstart to 99
vim.o.foldlevelstart = 99

-- Hide line numbers in terminal windows
vim.api.nvim_create_autocmd("TermOpen", {
	pattern = "term://*",
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
		vim.bo.filetype = "terminal"
	end,
})
