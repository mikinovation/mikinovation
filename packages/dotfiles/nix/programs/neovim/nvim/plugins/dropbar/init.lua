local dropbar = {}

function dropbar.config()
	return {
		"Bekaboo/dropbar.nvim",
		branch = "master",
		commit = "72807fded05b0222c8cf583802c8cf1e128e1e60",
		event = "VeryLazy",
		-- optional, but required for fuzzy finder support
		dependencies = {
			require("plugins.telescope-fzf-native").config(),
		},
		opts = {
			sources = {
				path = {
					unique = true,
				},
			},
		},
		config = function(_, opts)
			require("dropbar").setup(opts)
			require("plugins.dropbar.keymaps").setup()
		end,
	}
end

return dropbar
