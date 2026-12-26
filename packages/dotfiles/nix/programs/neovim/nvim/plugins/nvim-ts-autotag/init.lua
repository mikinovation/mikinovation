local nvimTsAutotag = {}

function nvimTsAutotag.config()
	return {
		"windwp/nvim-ts-autotag",
		branch = "main",
		commit = "1d0a655cbb22cfd01d489bf95e990b40d075b477",
		event = "InsertEnter",
		config = true,
	}
end

return nvimTsAutotag
