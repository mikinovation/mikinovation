local nvimTsAutotag = {}

function nvimTsAutotag.config()
	return {
		"windwp/nvim-ts-autotag",
		branch = "main",
		commit = "dbecc3dacf47cfb6a68c444fc2243034986a61ee",
		event = "InsertEnter",
		config = true,
	}
end

return nvimTsAutotag
