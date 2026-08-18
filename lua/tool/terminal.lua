-- 浮动终端模块（增强版）：支持多终端实例、居中/右侧布局切换
local win = require("tool.依赖.window")
local api = vim.api
local buffers = {} -- 所有终端缓冲区
local win_positions = {} -- 每个终端的布局
local toggle_term = {}
local infos = {
  idx = 0,
}

local float_opt_center = {
  width = 0.8,
  height = 0.8,
  title = " 终端 ",
  relative = "editor",
  row = "c",
  col = "c",
}

local float_opt_right = {
  width = -0.25,
  height = 0.9,
  title = " 终端 ",
  relative = "editor",
  row = "t",
  col = "r",
}

--- 生成终端窗口标题：进程名 + 序号/总数（如 " bash 2/3 "）
---@param idx integer 终端索引（1 起）
---@return string
local function make_title(idx)
  local bufnr = buffers[idx]
  local proc = "终端"
  if bufnr then
    -- 解析 term://cwd//pid:cmd 形式的缓冲区名，取进程名首词
    local name = api.nvim_buf_get_name(bufnr)
    local pid_cmd = name:match("term://.*//%d+:(.*)$")
    if pid_cmd then
      proc = pid_cmd:match("^%S+") or "终端"
    end
  end
  return string.format(" %s %d/%d ", proc, idx, #buffers)
end

--- 更新浮动窗口标题（多终端时显示当前是第几个）
---@param winid integer
---@param idx integer
local function update_title(winid, idx)
  pcall(api.nvim_win_set_config, winid, { title = make_title(idx) })
end

--- 在浮动窗口中打开已有终端缓冲区
---@param bufnr integer
---@return integer bufnr
---@return integer winid
local function toggle_open(bufnr)
  api.nvim_set_option_value("modified", false, { buf = bufnr })
  local _, winid = win.new_float(win_positions[bufnr], true, true):wininfo()
  update_title(winid, infos.idx)
  return bufnr, winid
end

--- 新建终端
function toggle_term.new()
  if infos.winid then
    toggle_term.quit()
  end

  infos.idx = infos.idx + 1
  infos.bufnr, infos.winid = win.new_float(float_opt_center, true, true):wininfo()
  vim.cmd("term")
  table.insert(buffers, infos.bufnr)
  win_positions[infos.bufnr] = float_opt_center
  update_title(infos.winid, infos.idx) -- term 启动后才可解析进程名
end

--- 打开/关闭终端（首次调用自动创建）
function toggle_term.toggle()
  if #buffers == 0 then
    toggle_term.new()
    return
  end

  if infos.winid then
    toggle_term.quit()
  else
    infos.bufnr = buffers[infos.idx]
    win_positions[infos.bufnr].bufnr = infos.bufnr
    infos.bufnr, infos.winid = toggle_open(infos.bufnr)
    vim.cmd("startinsert")
  end
end

--- 关闭终端窗口（保留缓冲区）
function toggle_term.quit()
  pcall(api.nvim_win_close, infos.winid, true)
  infos.winid = nil
end

--- 删除当前终端
function toggle_term.delete()
  table.remove(buffers, infos.idx)
  infos.idx = infos.idx - 1 > 0 and infos.idx - 1 or #buffers
  toggle_term.quit()
  api.nvim_buf_delete(infos.bufnr, { force = true })
end

--- 切换到下一个终端
function toggle_term.next()
  if not infos.winid then
    return
  end

  toggle_term.quit()
  infos.idx = infos.idx + 1 <= #buffers and infos.idx + 1 or 1
  infos.bufnr = buffers[infos.idx]
  win_positions[infos.bufnr].bufnr = infos.bufnr
  infos.bufnr, infos.winid = toggle_open(infos.bufnr)
end

--- 切换到上一个终端
function toggle_term.prev()
  if not infos.winid then
    return
  end

  toggle_term.quit()
  infos.idx = infos.idx - 1 > 0 and infos.idx - 1 or #buffers
  infos.bufnr = buffers[infos.idx]
  win_positions[infos.bufnr].bufnr = infos.bufnr
  infos.bufnr, infos.winid = toggle_open(infos.bufnr)
end

--- 移到右侧栏
function toggle_term.right()
  if not infos.winid then
    return
  end

  win_positions[infos.bufnr] = float_opt_right
  win_positions[infos.bufnr].bufnr = infos.bufnr
  toggle_term.quit()
  infos.bufnr, infos.winid = toggle_open(infos.bufnr)
end

--- 居中显示
function toggle_term.center()
  if not infos.winid then
    return
  end

  win_positions[infos.bufnr] = float_opt_center
  win_positions[infos.bufnr].bufnr = infos.bufnr
  toggle_term.quit()
  infos.bufnr, infos.winid = toggle_open(infos.bufnr)
end

--- 居中 ↔ 右侧布局循环切换（无终端时先创建）
function toggle_term.cycle_layout()
  if #buffers == 0 then
    toggle_term.new()
    return
  end
  if not infos.winid then
    toggle_term.toggle()
    return
  end
  if win_positions[infos.bufnr] == float_opt_right then
    toggle_term.center()
  else
    toggle_term.right()
  end
end

return toggle_term
