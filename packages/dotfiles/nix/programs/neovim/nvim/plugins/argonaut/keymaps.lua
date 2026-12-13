local M = {}

function M.setup()
	vim.keymap.set("n", "<leader>aw", ":ArgonautToggle<CR>", { desc = "Argonaut toggle wrap" })
end

return M
