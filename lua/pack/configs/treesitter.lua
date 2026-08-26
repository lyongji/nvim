-- 语法解析：nvim-treesitter（提供树状语法解析器与查询）
-- 注意：本插件不支持懒加载，重写版要求 Neovim 0.12+ 与 tree-sitter-cli >= 0.26.1
local P = {
	name = "nvim-treesitter",
	build_cmd = ":TSUpdate", -- 插件更新后自动把已装解析器升级到配套版本
}

PackUtils.load(P, function()
	require("nvim-treesitter").setup({
		-- 解析器安装到数据目录（自动置于 runtimepath 最前）
		install_dir = vim.fn.stdpath("data") .. "/site",
	})

	-- 安装常用语言解析器（已装的无操作）；新增语言时在这里追加并行安装
	require("nvim-treesitter").install({
		"c", "cpp", "python", "rust", "go", "sql",
		"bash", "make", "cmake", "comment", "diff",
		"lua", "vim", "vimdoc",
		"markdown", "markdown_inline", "json", "yaml", "toml", "xml",
		"html", "css", "javascript", "typescript",
		"gdscript", "gdshader", -- Godot：供 godotdev.nvim 高亮（auto_setup 已关闭，解析器必须显式安装）
	})

	-- 启用 treesitter 高亮（解析器缺失的文件类型 pcall 兜底跳过）
	vim.api.nvim_create_autocmd("FileType", {
		callback = function()
			pcall(vim.treesitter.start)
		end,
	})
end)