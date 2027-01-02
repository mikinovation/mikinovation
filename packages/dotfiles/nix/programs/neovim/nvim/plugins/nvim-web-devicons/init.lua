local nvimWebDevicons = {}

function nvimWebDevicons.config()
	return {
		"nvim-tree/nvim-web-devicons",
		branch = "master",
		commit = "1058ecdb7f3b6395dd464b02581ee0e4b1ff44d9",
		enabled = vim.g.have_nerd_font,
		opts = {
			prefer_extension = true,
		},
	}
end

return nvimWebDevicons
