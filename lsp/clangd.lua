---@brief
---
--- https://clangd.llvm.org/installation.html
---
--- - **注意：** 推荐使用 Clang >= 11！参见 [#23](https://github.com/neovim/nvim-lspconfig/issues/23)。
--- - 如果 `compile_commands.json` 位于构建目录中，你应该将其符号链接到源代码树的根目录。
---   ```
---   ln -s /path/to/myproject/build/compile_commands.json /path/to/myproject/
---   ```
--- - clangd 依赖于一个指定为 compile_commands.json 的 [JSON 编译数据库](https://clang.llvm.org/docs/JSONCompilationDatabase.html)，
---   参见 https://clangd.llvm.org/installation#compile_commandsjson

-- https://clangd.llvm.org/extensions.html#switch-between-sourceheader
local function switch_source_header(bufnr, client)
	local method_name = "textDocument/switchSourceHeader"
	---@diagnostic disable-next-line:param-type-mismatch
	if not client or not client:supports_method(method_name) then
		return vim.notify(("当前缓冲区上没有任何服务器支持方法 %s"):format(method_name))
	end
	local params = vim.lsp.util.make_text_document_params(bufnr)
	---@diagnostic disable-next-line:param-type-mismatch
	client:request(method_name, params, function(err, result)
		if err then
			error(tostring(err))
		end
		if not result then
			vim.notify("无法确定对应的文件")
			return
		end
		vim.cmd.edit(vim.uri_to_fname(result))
	end, bufnr)
end

local function symbol_info(bufnr, client)
	local method_name = "textDocument/symbolInfo"
	---@diagnostic disable-next-line:param-type-mismatch
	if not client or not client:supports_method(method_name) then
		return vim.notify("未找到 Clangd 客户端", vim.log.levels.ERROR)
	end
	local win = vim.api.nvim_get_current_win()
	local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
	---@diagnostic disable-next-line:param-type-mismatch
	client:request(method_name, params, function(err, res)
		if err or #res == 0 then
			-- Clangd 始终返回一个错误，没有理由解析它
			return
		end
		local container = string.format("容器: %s", res[1].containerName) ---@type string
		local name = string.format("名称: %s", res[1].name) ---@type string
		vim.lsp.util.open_floating_preview({ name, container }, "", {
			height = 2,
			width = math.max(string.len(name), string.len(container)),
			focusable = false,
			focus = false,
			title = "符号信息",
		})
	end, bufnr)
end

---@class ClangdInitializeResult: lsp.InitializeResult
---@field offsetEncoding? string

---@type vim.lsp.Config
return {
	cmd = {
		"clangd",
		"--background-index", -- 后台索引，加速大项目跳转
		"--clang-tidy", -- 启用 clang-tidy 静态分析
		"--header-insertion=iwyu", -- 自动插入缺失的头文件
		"--completion-style=detailed", -- 补全项显示详细信息
		"--function-arg-placeholders=true", -- 函数补全时插入参数占位符
		"--fallback-style=llvm", -- 无 .clang-format 时使用 LLVM 风格
	},

	filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
	root_markers = {
		".clangd",
		".clang-tidy",
		".clang-format",
		"compile_commands.json",
		"compile_flags.txt",
		"configure.ac", -- AutoTools
		".git",
	},
	get_language_id = function(_, ftype)
		local t = { objc = "objective-c", objcpp = "objective-cpp", cuda = "cuda-cpp" }
		return t[ftype] or ftype
	end,
	capabilities = {
		textDocument = {
			completion = {
				editsNearCursor = true,
			},
		},
		offsetEncoding = { "utf-8", "utf-16" },
	},
	-- clangd 内置 inlay hints，无需额外配置
	init_options = {
		clangdFileStatus = true, -- 在状态栏显示文件解析状态
	},
	---@param init_result ClangdInitializeResult
	on_init = function(client, init_result)
		if init_result.offsetEncoding then
			client.offset_encoding = init_result.offsetEncoding
		end
	end,
	on_attach = function(client, bufnr)
		vim.api.nvim_buf_create_user_command(bufnr, "LspClangdSwitchSourceHeader", function()
			switch_source_header(bufnr, client)
		end, { desc = "在源文件/头文件之间切换" })

		vim.api.nvim_buf_create_user_command(bufnr, "LspClangdShowSymbolInfo", function()
			symbol_info(bufnr, client)
		end, { desc = "显示符号信息" })
	end,
}
