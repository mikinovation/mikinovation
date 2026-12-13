local argonaut = {}

function argonaut.config()
	return {
		"~foosoft/argonaut.nvim",
		url = "https://git.sr.ht/~foosoft/argonaut.nvim",
		branch = "master",
		commit = "b4d6b72e6030b590bd2f415e4097cab63804844c",
		cmd = "ArgonautToggle",
		-- Keep in sync with plugins/argonaut/keymaps.lua
		keys = {
			{ "<leader>aw", desc = "Argonaut toggle wrap" },
		},
		opts = {},
		config = function(_, opts)
			require("argonaut").setup(opts)
			require("plugins.argonaut.keymaps").setup()
		end,
	}
end

return argonaut
