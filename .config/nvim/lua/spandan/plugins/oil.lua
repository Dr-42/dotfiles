return {
	"stevearc/oil.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	-- Everything not listed here uses oil's default (:help oil.config).
	-- NOTE: this table used to live under a `setup` key, which lazy.nvim
	-- does not recognize -- the settings were silently never applied.
	opts = {
		-- Oil takes over directory buffers (`vim .`, `:e src/`, <leader>fo).
		default_file_explorer = true,
		columns = { "icon", "size", "mtime" },
		-- Deleted files go to the trash instead of being removed permanently.
		delete_to_trash = true,
		-- Watch the filesystem and reload oil buffers on external changes.
		-- (Renamed from experimental_watch_for_changes.)
		watch_for_changes = true,
	},
}
