local lazydev = {}

function lazydev.config()
	return {
		"folke/lazydev.nvim",
		branch = "main",
		commit = "0583847fc59842925555f133113fe920dbce07c8",
		ft = "lua",
		opts = {
			library = {
				{ path = "luvit-meta/library", words = { "vim%.uv" } },
			},
		},
	}
end

return lazydev
