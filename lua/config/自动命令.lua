-- 复制（yank）后高亮选区
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("highlight_yank", { clear = true }),
	pattern = "*",
	desc = "复制后高亮选区",
	callback = function()
		vim.highlight.on_yank({ timeout = 200, visual = true })
	end,
})

-- 恢复上次编辑会话中的光标位置
vim.api.nvim_create_autocmd("BufReadPost", {
	callback = function(args)
		local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(args.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			vim.api.nvim_win_set_cursor(0, mark)
			-- 稍后居中，确保在渲染完成后再生效
			vim.schedule(function()
				vim.cmd("normal! zz")
			end)
		end
	end,
})


-- Nim 语言 Treesitter 支持（解析器在 parser/ 目录）
vim.treesitter.language.register("nim", { "nim", "nimble", "nims" })
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
	pattern = { "*.nim", "*.nimble", "*.nims" },
	callback = function()
		vim.treesitter.start(0, "nim")
	end,
})

-- Odin 语言 Treesitter 支持（解析器在 parser/ 目录）
vim.treesitter.language.register("odin", { "odin" })
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
	pattern = { "*.odin" },
	callback = function()
		vim.treesitter.start(0, "odin")
	end,
})
