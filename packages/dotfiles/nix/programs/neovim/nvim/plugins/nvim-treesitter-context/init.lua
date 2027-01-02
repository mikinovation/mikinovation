local nvimTreesitterContext = {}

function nvimTreesitterContext.config()
	return {
		"nvim-treesitter/nvim-treesitter-context",
		branch = "master",
		commit = "31ec3ecf0e9b3b62d6e725e4aeba5c4d19699800",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			require("treesitter-context").setup()
		end,
	}
end

return nvimTreesitterContext
