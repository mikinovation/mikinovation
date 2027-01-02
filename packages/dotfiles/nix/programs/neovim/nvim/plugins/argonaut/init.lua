local argonaut = {}

function argonaut.config()
	return {
		"~foosoft/argonaut.nvim",
		url = "https://git.sr.ht/~foosoft/argonaut.nvim",
		branch = "master",
		commit = "85482d719512a678c2f283714fa96373b9417912",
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
