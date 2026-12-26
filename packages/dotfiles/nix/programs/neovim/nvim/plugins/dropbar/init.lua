local dropbar = {}

function dropbar.config()
	return {
		"Bekaboo/dropbar.nvim",
		branch = "master",
		commit = "11df183526125bfd723ec8531c8dca908d898952",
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
