vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.cmd([[
  augroup AutoSave
    autocmd!
    autocmd InsertLeave,TextChanged * silent! write
  augroup END
]])
vim.filetype.add({
	extension = {
		jsonl = "json",
		jinja = "jinja",
		jinja2 = "jinja",
		j2 = "jinja",
		njk = "nunjucks",
	},
})
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.highlight.on_yank()
	end,
})
