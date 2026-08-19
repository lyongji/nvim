local pms = vim.api.nvim_get_hl(0, { name = "PmenuSel", link = false })
local dir = vim.api.nvim_get_hl(0, { name = "Directory", link = false })
local vis = vim.api.nvim_get_hl(0, { name = "Visual", link = false })
vim.api.nvim_set_hl(0, "StlMode", { fg = pms.fg, bg = vis.bg })
vim.api.nvim_set_hl(0, "StlGit", { fg = dir.fg, bg = pms.bg })

local modes = {
	n = "NORMAL",
	i = "INSERT",
	v = "VISUAL",
	V = "V-LINE",
	["\22"] = "V-BLOCK",
	c = "COMMAND",
	t = "TERMINAL",
	R = "REPLACE",
	s = "SELECT",
	S = "S-LINE",
	["\19"] = "S-BLOCK",
}

--- 格式化文件大小
---@return string
local function format_size()
	local fname = vim.api.nvim_buf_get_name(0)
	local fsize = fname ~= "" and vim.fn.getfsize(fname)
	if not fsize or fsize < 0 then
		return ""
	end
	if fsize >= 1048576 then
		return string.format("%.1fM", fsize / 1048576)
	elseif fsize >= 1024 then
		return string.format("%.1fK", fsize / 1024)
	end
	return fsize .. "B"
end

function _G._statusline()
	local mode = modes[vim.fn.mode()] or vim.fn.mode():upper()
	local branch = vim.b.git_branch and "%#StlGit# " .. vim.b.git_branch .. " %*" or ""
	local path = vim.b.rel_path or "%f"

	-- 宏录制指示
	local recording = vim.fn.reg_recording()
	local rec = recording ~= "" and "%#StlMode# ●" .. recording .. " %*" or ""

	-- 诊断计数
	local diag = ""
	local counts = vim.diagnostic.count(0) or {}
	local labels = { " ", " ", " ", " " }
	local hls = { "DiagnosticError", "DiagnosticWarn", "DiagnosticInfo", "DiagnosticHint" }
	for i = 1, 4 do
		if counts[i] and counts[i] > 0 then
			diag = diag .. "%#" .. hls[i] .. "#" .. labels[i] .. counts[i] .. "%* "
		end
	end

	-- 文件大小与编码
	local size = format_size()
	local enc = vim.bo.fileencoding or vim.o.encoding

	return "%#StlMode# " .. mode .. " %*" .. rec .. branch .. " " .. path .. "%=" .. diag
		.. vim.bo.filetype .. " " .. size .. " " .. enc .. " %l:%c"
end

-- 异步 git 信息查询句柄（BufEnter 时复用/关闭，避免同步阻塞）
local git_jobs = {}

vim.api.nvim_create_autocmd("BufEnter", {
	callback = function(ev)
		local bufnr = ev.buf
		-- 终止上一次未完成的查询，只保留最新缓冲区的结果
		for _, job in ipairs(git_jobs) do
			job:kill()
		end
		git_jobs = {}

		if vim.api.nvim_buf_get_name(bufnr) == "" then
			vim.b[bufnr].git_branch = nil
			vim.b[bufnr].rel_path = nil
			return
		end

		-- 分支名（非 git 仓库或 detached HEAD 时为空）
		git_jobs[1] = vim.system({ "git", "branch", "--show-current" }, { text = true }, function(out)
			-- vim.system 回调在 fast event 上下文，访问 nvim API 需推迟到正常事件阶段
			vim.schedule(function()
				if not vim.api.nvim_buf_is_valid(bufnr) then return end
				local b = vim.fn.trim(out.stdout or "")
				vim.b[bufnr].git_branch = (out.code == 0 and b ~= "") and b or nil
				vim.cmd("redrawstatus!")
			end)
		end)
		-- 仓库根目录 → 相对路径
		git_jobs[2] = vim.system({ "git", "rev-parse", "--show-toplevel" }, { text = true }, function(out)
			vim.schedule(function()
				if not vim.api.nvim_buf_is_valid(bufnr) then return end
				local root = out.code == 0 and vim.fn.trim(out.stdout or "") or ""
				local fname = vim.fn.expand("#" .. bufnr .. ":p")
				vim.b[bufnr].rel_path = root ~= "" and fname:sub(#root + 2) or vim.fn.fnamemodify(fname, ":~")
				vim.cmd("redrawstatus!")
			end)
		end)
	end,
})

vim.api.nvim_create_autocmd("DiagnosticChanged", {
	callback = function()
		vim.cmd("redrawstatus!")
	end,
})

-- 录制宏、模式变化时刷新状态栏（录制指示、模式名）
vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave", "ModeChanged" }, {
	callback = function()
		vim.cmd("redrawstatus!")
	end,
})

vim.o.statusline = "%!v:lua._statusline()"

-- =========================================================================
-- 状态列（stc）：诊断/git 符号 + 行号 + 断行标记，合并到一列
-- =========================================================================

--- 查找当前行指定前缀的符号（诊断/版本控制标记）
---@param name string 符号高亮组前缀，如 "Diagnostic"
---@return function
--- 查找当前行指定前缀的符号（诊断标记）
---@param name string 符号高亮组前缀，如 "Diagnostic"
---@return function
local function get_signs(name)
	return function()
		local winid = vim.g.statusline_winid or vim.api.nvim_get_current_win()
		local bufnr = vim.api.nvim_win_get_buf(winid)
		local it = vim
			.iter(vim.api.nvim_buf_get_extmarks(bufnr, -1, 0, -1, { details = true, type = "sign" }))
			:find(function(item)
				return item[2] == vim.v.lnum - 1
					and item[4].sign_hl_group
					and item[4].sign_hl_group:find(name)
			end)
		return not it and "  " or ("%%#%s#%s%%*"):format(it[4].sign_hl_group, it[4].sign_text)
	end
end

--- 生成状态列内容（相对行号 + 诊断符号）
function _G.show_stc()
	local stc_diagnostic = get_signs("Diagnostic")

	local function show_break()
		-- 折行虚拟行：显示竖线标记
		if vim.v.virtnum > 0 then
			return (" "):rep(math.floor(math.ceil(math.log10(vim.v.lnum))) - 1) .. ""
		end
		-- 上方折叠：不显示行号
		if vim.v.virtnum < 0 then
			return ""
		end
		-- 相对行号（与 relativenumber 一致）
		return tostring(math.abs(vim.v.lnum - vim.fn.line(".")))
	end
	return ("%s%%=%s"):format(stc_diagnostic(), show_break())
end

vim.opt.stc = "%!v:lua.show_stc()"
