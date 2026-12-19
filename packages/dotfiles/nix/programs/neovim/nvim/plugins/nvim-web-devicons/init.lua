local nvimWebDevicons = {}

function nvimWebDevicons.config()
	return {
		"nvim-tree/nvim-web-devicons",
		branch = "master",
		commit = "a4ae0b8c865d28e45eb364168ec0548cc54ab82b",
		enabled = vim.g.have_nerd_font,
		opts = {
			prefer_extension = true,
		},
	}
end

return nvimWebDevicons
