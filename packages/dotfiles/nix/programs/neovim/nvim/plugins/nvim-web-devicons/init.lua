local nvimWebDevicons = {}

function nvimWebDevicons.config()
	return {
		"nvim-tree/nvim-web-devicons",
		branch = "master",
		commit = "ff24e6b2dca4468aceb55418aa6938273dadb8eb",
		enabled = vim.g.have_nerd_font,
		opts = {
			prefer_extension = true,
		},
	}
end

return nvimWebDevicons
