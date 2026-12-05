local nvimWebDevicons = {}

function nvimWebDevicons.config()
	return {
		"nvim-tree/nvim-web-devicons",
		branch = "master",
		commit = "55ded669f2adc8bbf486a2f1a4c27e25d67f0e5e",
		enabled = vim.g.have_nerd_font,
	}
end

return nvimWebDevicons
