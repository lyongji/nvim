-- Nim Tortoise 语言服务器（nimlangserver 的重写；配置走 nimTortoise.* 命名空间）
-- 依赖 nimsuggest（与 nim 编译器版本需匹配，见 README 校验章节）
return {
	cmd = { "nimtortoise" },
	filetypes = { "nim", "nims", "nimble" },
	root_markers = { "*.nimble", "nim.cfg", ".git" },
	single_file_support = true,
	init_options = {},
	settings = {
		nimTortoise = {
			maxNimsuggestProcesses = 2, -- 限制 nimsuggest 进程池，避免大项目消耗过多内存
			checkOnSave = false, -- README 默认 false；大项目建议保持 false 避免保存时全量诊断
			nimsuggestIdleTimeout = 300000, -- 空闲 5 分钟后回收 nimsuggest 进程
		},
	},
}
