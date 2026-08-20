-- Odin 语言服务器（OLS）
-- odin 编译器路径按本机安装位置显式指定，避免依赖 PATH
return {
	cmd = { "ols" },
	filetypes = { "odin" },
	root_markers = { "ols.json", ".git" },
	single_file_support = true,
	settings = {
		odin_command = "/home/lyj/软件/odin/odin",
		enable_semantic_tokens = true, -- 语法高亮（语义 token）
		enable_format = true, -- ols 侧格式化（保存时由 odinfmt 接管，见代码格式化.lua）
	},
}
