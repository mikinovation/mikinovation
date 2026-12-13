local nvimTreesitterContext = {}

function nvimTreesitterContext.config()
	return {
		"nvim-treesitter/nvim-treesitter-context",
		branch = "master",
		commit = "67f432e59ebddc2a65535b81750cb68e73d11e01",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			require("treesitter-context").setup()
		end,
	}
end

return nvimTreesitterContext
