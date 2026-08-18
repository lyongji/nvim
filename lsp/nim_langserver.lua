return {
	cmd = { "nimlangserver" },
	filetypes = { "nim", "nims", "nimble" },
	root_markers = { "*.nimble", "nim.cfg", ".git" },
	single_file_support = true,
	settings = {
		nim = {
			nimsuggestPath = "~/.nimble/nimbinaries/nim-2.2.10/bin/nimsuggest",
			inlayHints = {
				-- 暂时关闭所有 inlay hints 功能以减少崩溃可能
				typeHints = true,
				parameterHints = true,
				exceptionHints = true,
			},
			nimsuggestTimeout = 300000000,
			-- 禁用自动检查功能
			useNimCheck = true,
		},
	},
}
