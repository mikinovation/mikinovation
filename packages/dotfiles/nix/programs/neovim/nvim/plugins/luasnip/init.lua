local luasnip = {}

function luasnip.config()
	return {
		"L3MON4D3/LuaSnip",
		branch = "master",
		commit = "8f449f085441b134cc7c14f7b4cb55b881f6871a",
		build = "make install_jsregexp",
		dependencies = {
			require("plugins.friendly-snippets").config(),
		},
	}
end

return luasnip
