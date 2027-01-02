local nvimAutopairs = {}

function nvimAutopairs.config()
	return {
		"windwp/nvim-autopairs",
		branch = "master",
		commit = "f44225babc62e66ab77e4a9ab3af5223cbe518e4",
		event = "InsertEnter",
		config = true,
	}
end

return nvimAutopairs
