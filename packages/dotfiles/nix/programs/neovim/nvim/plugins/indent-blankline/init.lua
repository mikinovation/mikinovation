local indentBlankline = {}

function indentBlankline.config()
	return {
		"lukas-reineke/indent-blankline.nvim",
		branch = "master",
		commit = "241f445e6b6e71880a5c535d450e36d9e85c9f61",
		main = "ibl",
		event = { "BufReadPost", "BufNewFile" },
		opts = {},
	}
end

return indentBlankline
