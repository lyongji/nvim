---@brief
---
--- https://github.com/microsoft/pyright
---
--- `pyright`，一个用于 Python 的静态类型检查器和语言服务器

local function set_python_path(command)
	local path = command.args
	local clients = vim.lsp.get_clients({
		bufnr = vim.api.nvim_get_current_buf(),
		name = "pyright",
	})
	for _, client in ipairs(clients) do
		if client.settings then
			client.settings.python =
				vim.tbl_deep_extend("force", client.settings.python --[[@as table]], { pythonPath = path })
		else
			client.config.settings =
				vim.tbl_deep_extend("force", client.config.settings, { python = { pythonPath = path } })
		end
		client:notify("workspace/didChangeConfiguration", { settings = nil })
	end
end

---@type vim.lsp.Config
return {
	cmd = { "pyright-langserver", "--stdio" },
	filetypes = { "python" },
	root_markers = {
		"pyrightconfig.json",
		"pyproject.toml",
		"setup.py",
		"setup.cfg",
		"requirements.txt",
		"Pipfile",
		".git",
	},
	---@type lspconfig.settings.pyright
	settings = {
		python = {
			analysis = {
				autoSearchPaths = true,
				useLibraryCodeForTypes = true,
				diagnosticMode = "openFilesOnly",
			},
		},
	},
	on_attach = function(client, bufnr)
		vim.api.nvim_buf_create_user_command(bufnr, "LspPyrightOrganizeImports", function()
			local params = {
				command = "pyright.organizeimports",
				arguments = { vim.uri_from_bufnr(bufnr) },
			}

			-- 直接使用 client.request()，因为 "pyright.organizeimports" 是私有的
			-- （未通过 capabilities 公开），而 client:exec_cmd() 会拒绝调用。
			-- https://github.com/neovim/neovim/blob/c333d64663d3b6e0dd9aa440e433d346af4a3d81/runtime/lua/vim/lsp/client.lua#L1024-L1030
			---@diagnostic disable-next-line: param-type-mismatch
			client.request("workspace/executeCommand", params, nil, bufnr)
		end, {
			desc = "整理导入",
		})
		vim.api.nvim_buf_create_user_command(bufnr, "LspPyrightSetPythonPath", set_python_path, {
			desc = "使用提供的 Python 路径重新配置 pyright",
			nargs = 1,
			complete = "file",
		})
	end,
}
