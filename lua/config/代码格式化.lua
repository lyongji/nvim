local M = {}

-- 用户可配置：文件类型 -> shell 命令（经 stdin/stdout 传输）
M.formatters = {
	lua = "stylua -",
	odin = "odinfmt -stdin",
	javascript = "prettier --stdin-filepath %",
	typescript = "prettier --stdin-filepath %",
	typescriptreact = "prettier --stdin-filepath %",
	json = "prettier --stdin-filepath %",
}

vim.api.nvim_create_autocmd("BufWritePre", {
	callback = function(args)
		local bufnr = args.buf
		local ft = vim.bo[bufnr].filetype
		local bufname = vim.api.nvim_buf_get_name(bufnr)

		-- 跳过 xmake.lua（xmake 项目文件，不适合 stylua 重排）
		if vim.fn.fnamemodify(bufname, ":t") == "xmake.lua" then
			return
		end

		local cmd = M.formatters[ft]

		if cmd then
			-- 将 % 替换为实际缓冲区路径（供需要路径的工具使用）
			local resolved = cmd:gsub("%%", bufname)

			local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
			local input = table.concat(lines, "\n")

			local output = vim.fn.system(resolved, input)

			if vim.v.shell_error == 0 then
				local formatted = vim.split(output, "\n", { plain = true })
				-- 去掉 shell 命令常常追加的末尾空行
				if formatted[#formatted] == "" then
					table.remove(formatted)
				end
				vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, formatted)
			end
		else
			-- 没有外部格式化器：改用 LSP
			for _, cl in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
				if cl:supports_method("textDocument/formatting") then
					vim.lsp.buf.format({ bufnr = bufnr, async = false })
					break
				end
			end
		end
	end,
})

return M
