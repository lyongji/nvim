-- 语法解析：nvim-treesitter（提供树状语法解析器与查询）
-- 注意：本插件不支持懒加载，重写版要求 Neovim 0.12+ 与 tree-sitter-cli >= 0.26.1
local P = {
	name = "nvim-treesitter",
	build_cmd = ":TSUpdate", -- 插件更新后自动升级已安装解析器
}

PackUtils.load(P, function()
	local treesitter = require("nvim-treesitter")

	-- 1. 配置解析器安装目录（置于 runtimepath 最前）
	treesitter.setup({
		install_dir = vim.fn.stdpath("data") .. "/site",
	})

	-- 2. 按语言分类，批量安装解析器（仅安装未安装的）
	local languages = {
		-- 系统/通用
		"bash",
		"make",
		"cmake",
		"diff",
		-- 编程语言
		"c",
		"cpp",
		"python",
		-- "rust",
		-- 配置与标记
		"lua",
		"vim",
		"vimdoc",
		"markdown",
		"markdown_inline",
		"json",
		"yaml",
		-- "toml",
		-- "xml",
		-- "html",
		-- "css",
		-- "javascript",
		-- "typescript",
		-- Godot 专用（需显式安装，因 auto_setup = false）
		-- "gdscript",
		-- "gdshader",
		-- 额外常用
		"comment",
	}

	-- 只安装尚未安装的解析器，避免重复操作和网络请求
	local installed = vim.treesitter.language.get_installed_parsers() or {}
	local to_install = vim.tbl_filter(function(lang)
		return not vim.tbl_contains(installed, lang)
	end, languages)

	if #to_install > 0 then
		treesitter.install(to_install)
	end

	-- 3. 启用 treesitter 高亮（仅对支持的文件类型，安全容错）
	vim.api.nvim_create_autocmd("FileType", {
		group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
		callback = function(args)
			local buf = args.buf
			-- 避免重复启动高亮（若已经启用则跳过）
			if vim.treesitter.get_parser(buf) then
				return
			end
			pcall(vim.treesitter.start, buf)
		end,
		desc = "为支持的文件类型启用 Treesitter 高亮",
	})
end)
