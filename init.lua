vim.loader.enable() -- Lua 字节码缓存，加速启动
vim.g.mapleader = " "

-- 禁用不需要的内置插件（文件树已由 yazi 接管，netrw 一并禁用）
for _, name in ipairs({
	"loaded_gzip",
	"loaded_tar",
	"loaded_tarPlugin",
	"loaded_zip",
	"loaded_zipPlugin",
	"loaded_getscript",
	"loaded_getscriptPlugin",
	"loaded_vimball",
	"loaded_vimballPlugin",
	"loaded_2html_plugin",
	"loaded_logiPat",
	"loaded_rrhelper",
	"loaded_netrw",
	"loaded_netrwPlugin",
}) do
	vim.g[name] = 1
end

-- 实验性 UI2（:messages 等新式 UI，按 g< 查看消息历史）
require("vim._core.ui2").enable({ enable = true })

require("config.init") -- 基础配置统一入口
require("tool.init") -- 工具集
require("pack.plugins") -- 插件管理（A/B 档插件）
