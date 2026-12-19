local tokyonight = {}

function tokyonight.config()
	return { -- You can easily change to a different colorscheme.
		"folke/tokyonight.nvim",
		branch = "main",
		commit = "590951094a8f0b422b17c45788500fd719de86aa",
		priority = 1000, -- Make sure to load this before all the other start plugins.
		init = function()
			vim.cmd.colorscheme("tokyonight-night")
			vim.cmd("hi Normal guibg=NONE ctermbg=NONE")
			vim.cmd("hi TelescopeNormal guibg=NONE ctermbg=NONE")
		end,
	}
end

return tokyonight
