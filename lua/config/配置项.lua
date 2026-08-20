-- ============================================================================
-- Neovim 选项（编辑体验优化）
-- ============================================================================

-- 显示与界面
vim.opt.number = true -- 绝对行号
vim.opt.relativenumber = true -- 相对行号
vim.opt.cursorline = true -- 高亮当前行
vim.opt.signcolumn = "yes" -- 始终显示符号列（用于诊断、git标记等）
vim.opt.termguicolors = true -- 启用真彩色（需要终端支持）
vim.opt.colorcolumn = "80" -- 在第80列高亮显示，提示代码宽度限制
vim.opt.list = true -- 显示不可见字符（空格、制表符等）
vim.opt.listchars = { -- 不可见字符的显示样式
	tab = "»·", -- 制表符显示为 »
	trail = "·", -- 行尾多余空格显示为 ·
	nbsp = "␣", -- 不间断空格显示为 ␣
}
-- 让全局默认边框变成rounded或single
vim.o.winborder = "rounded"
-- 状态栏与命令行（原生状态栏接管）
vim.opt.laststatus = 3 -- 全局状态栏
vim.opt.cmdheight = 0 -- 命令行高度为0，彻底隐藏底部那行
-- vim.opt.showmode = false -- --INSERT-- 等模式提示（状态栏已显示模式）
-- vim.opt.ruler = true -- 光标位置信息（状态栏已显示）

-- 行为与交互
vim.opt.confirm = true -- 退出前确认未保存修改
vim.opt.undofile = true -- 持久化撤销历史（保存到文件）
vim.opt.undolevels = 1000000 -- 最大撤销历史记录数
vim.opt.swapfile = false -- 已开启 undofile = true，不需要 swap 文件
vim.opt.autoread = true -- 文件被外部修改时自动重新读取
vim.opt.mouse = "a" -- 启用鼠标支持（所有模式）
vim.opt.wrap = true -- 自动换行
vim.opt.scrolloff = 4 -- 光标上下保留4行，保持视觉上下文
vim.opt.sidescrolloff = 8 -- 光标左右保留8列，水平滚动时保持上下文
vim.opt.winminwidth = 5 -- 窗口最小宽度（字符数）
vim.opt.splitbelow = true -- 水平拆分时新窗口在下方
vim.opt.splitright = true -- 垂直拆分时新窗口在右侧
vim.opt.splitkeep = "screen" -- 拆分窗口时保持当前屏幕布局
vim.opt.virtualedit = "block" -- 可视块模式下允许光标移到行尾之外
vim.opt.wildmode = "longest:full,full" -- 命令行补全模式：最长匹配后打开菜单
vim.opt.jumpoptions = "view" -- 跳转时保留视图位置
vim.opt.breakindent = true -- 折行时缩进对齐
vim.opt.pumheight = 15 -- 补全弹窗最大高度
vim.opt.winwidth = 25 -- 窗口最小宽度（字符数）
vim.opt.spelloptions = "camel" -- 拼写检查跳过驼峰单词内部

-- 缩进与格式
vim.opt.expandtab = true -- 按 Tab 时插入空格而非制表符
vim.opt.shiftwidth = 2 -- 自动缩进宽度为 2 空格
vim.opt.tabstop = 2 -- 制表符显示宽度为 2 空格
vim.opt.softtabstop = 2 -- 按 Tab/Backspace 时移动 2 个空格
vim.opt.shiftround = true -- 缩进时按 shiftwidth 的倍数取整
vim.opt.smartindent = true -- 智能自动缩进（适用于类 C 语言）
-- formatoptions 必须用 autocmd，否则被 ftplugin 覆盖
vim.api.nvim_create_autocmd("FileType", {
	callback = function()
		vim.opt_local.formatoptions = "jcroqlnt" -- 文本格式化选项：
	end,
})
-- j - 合并注释行时删除注释符
-- c - 自动格式化注释
-- r - 插入模式下回车自动插入注释符
-- o - 普通模式o/O自动插入注释符
-- q - 允许格式化注释
-- l - 长行不自动换行
-- n - 识别编号列表
-- t - 根据textwidth自动换行

-- 搜索与替换
vim.opt.ignorecase = true -- 搜索时忽略大小写
vim.opt.smartcase = true -- 智能大小写：搜索含大写字母时自动区分大小写
vim.opt.inccommand = "nosplit" -- 实时预览替换结果（不分割窗口）
-- 搜索外部工具（:grep 使用 ripgrep；模糊文件查找由 fzf-lua 接管）
vim.opt.grepprg = "rg --vimgrep --smart-case --hidden"
vim.opt.grepformat = "%f:%l:%c:%m"

-- 语言与拼写
vim.opt.spelllang = { "en", "cjk" } -- 拼写检查语言：英文和中文（忽略中文）
-- 大文件大小限制设置
vim.g.bigfile_size = 1024 * 1024 * 1.5 -- 1.5 MB，超过此大小视为大文件（用于禁用某些功能）
-- 设置编码格式
vim.o.fileencodings = "utf-8,gb2312,gb18030,gbk,ucs-bom,cp936,latin1"
vim.o.enc = "utf8"

-- =========================================================================
-- 折叠相关全局设置
-- =========================================================================
vim.o.foldcolumn = "0"    -- 不显示折叠列（原生折叠使用 foldtext 展示折叠行）
vim.o.foldlevel = 99      -- 默认展开所有折叠
vim.o.foldlevelstart = 99 -- 打开文件时默认展开所有折叠
vim.o.foldenable = true   -- 启用折叠功能
vim.o.foldmethod = "expr" -- treesitter 精确折叠（foldexpr 见 pack/configs/代码折叠.lua）

-- 特殊字符显示样式（折叠图标、分隔线等）
vim.opt.fillchars = {
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
}

-- =========================================================================
-- 剪贴板：自定义 xclip 托管（替代 nvim 内置 provider）
--
-- 内置 provider 的 xclip 问题：
--   1. 每次复制 spawn 一个常驻 xclip，随 nvim 退出永远不会清理，累积成
--      孤儿进程堆；selection owner 被指向已死/卡死的旧进程后，
--      浏览器（如 Firefox）请求剪贴板会永久"等待响应"。
--   2. xclip 以 nvim 子进程方式运行，nvim 退出时剪贴板随之丢失。
--
-- 这里改为：每次写入先清理旧常驻 xclip，再用脱离 nvim 的独立进程写入。
-- =========================================================================
vim.opt.clipboard = "unnamedplus"

local _XCLIP_SEL = "clipboard"

local function xclip_copy(lines, regtype)
	-- 清掉旧的常驻 xclip，保持 owner 唯一；防卡死残留
	-- ponytail: pkill 会清掉其他 nvim 实例的 xclip——X11 selection 本就可抢占，
	-- 双开互拷属已知取舍（内容覆盖无法避免），多实例场景考虑换 wl-clipboard
	vim.fn.system("pkill -x xclip 2>/dev/null")
	local text = table.concat(lines, "\n")
	-- 行wise 复制内容带尾换行
	if regtype and regtype:find("V") then
		text = text .. "\n"
	end
	-- setsid 脱离 nvim 进程树后后台启动 xclip：不随 nvim 退出而丢失，不阻塞
	vim.fn.system("printf '%s' " .. vim.fn.shellescape(text)
		.. " | setsid xclip -i -selection " .. _XCLIP_SEL .. " >/dev/null 2>&1 &")
end

local function xclip_paste()
	local out = vim.fn.system("xclip -o -selection " .. _XCLIP_SEL .. " 2>/dev/null")
	if vim.v.shell_error ~= 0 then
		return {}
	end
	return vim.split(out, "\n")
end

vim.g.clipboard = {
	name = "xclip-managed",
	copy = { ["+"] = xclip_copy, ["*"] = xclip_copy },
	paste = { ["+"] = xclip_paste, ["*"] = xclip_paste },
}

-- =========================================================================
-- 主题（由 pack/configs/主题色.lua 的 dracula 接管，此处不设置）
-- =========================================================================
