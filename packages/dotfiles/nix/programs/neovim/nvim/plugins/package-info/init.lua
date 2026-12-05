local packageInfo = {}

function packageInfo.config()
	return {
		"vuki656/package-info.nvim",
		branch = "master",
		commit = "26cf400c8807bba44be3d904e861badf82d94f55",
		ft = "json",
		dependencies = {
			require("plugins.nui").config(),
		},
		config = function()
			require("package-info").setup()
			require("plugins.package-info.keymaps").setup()
		end,
	}
end

return packageInfo
