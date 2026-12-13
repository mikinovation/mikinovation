local dropbar = {}

function dropbar.config()
	return {
		"Bekaboo/dropbar.nvim",
		branch = "master",
		commit = "3b82a6fe9a3b600c7f897df90a562ff44f58f4f5",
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
