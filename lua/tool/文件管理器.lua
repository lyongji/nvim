-- Yazi 文件管理器集成：浮动窗口中打开 yazi，选择文件后在指定方向打开
local api = vim.api
local win = require("tool.依赖.window")
local infos = {}

--- 读取 yazi 选择的文件并按方向打开
---@param open string 打开命令（edit/split/vsplit）
---@param opt? string 方向（left/down/up/right）
local function open_file(open, opt)
  if opt == "left" then
    vim.cmd("set nosplitright")
  elseif opt == "down" then
    vim.cmd("set splitbelow")
  elseif opt == "up" then
    vim.cmd("set nosplitbelow")
  elseif opt == "right" then
    vim.cmd("set splitright")
  end

  if vim.fn.filereadable(vim.fn.expand(infos.tempname)) == 1 then
    local filenames = vim.fn.readfile(infos.tempname)
    for _, filename in ipairs(filenames) do
      vim.cmd(open .. " " .. filename)
    end
  end
end

--- 清理临时文件并恢复工作目录
local function end_options()
  vim.fn.delete(infos.tempname)
  vim.cmd("silent! lcd " .. infos.workpath)
end

--- 打开 yazi 文件管理器
---@param open string 打开命令
---@param opt? string 方向
---@param use_cwd? boolean true=从工作目录启动（默认从当前文件目录）
local function yazi(open, opt, use_cwd)
  infos.workpath = vim.fn.getcwd()
  infos.filename = api.nvim_buf_get_name(0)
  infos.tempname = vim.fn.tempname()

  if use_cwd then
    -- 从工作目录启动：切回全局 cwd（当前窗口可能被 :lcd 改过）
    vim.cmd("silent! lcd " .. vim.fn.getcwd(-1))
  else
    vim.cmd("silent! lcd %:p:h") -- 从当前文件目录启动
  end

  local float_opt = {
    width = 0.8,
    height = 0.8,
    title = " Yazi ",
    relative = "editor",
    row = "c",
    col = "c",
  }

  if infos.bufnr then
    float_opt.bufnr = infos.bufnr
    api.nvim_set_option_value("modified", false, { buf = infos.bufnr })
  end

  infos.bufnr, infos.winid = win.new_float(float_opt, true, true):wininfo()

  -- yazi 需要 Esc 原样传递（关闭搜索框/退出），覆盖全局 t 模式 Esc 退出映射
  vim.keymap.set('t', '<Esc>', '<Esc>', { buffer = infos.bufnr, noremap = true })

  -- 从工作目录启动时不传当前文件（可能在工作目录之外，yazi 会定位失败）
  local yazi_cmd = use_cwd
    and string.format('yazi --chooser-file="%s"', infos.tempname)
    or string.format('yazi %s --chooser-file="%s"', infos.filename, infos.tempname)
  vim.fn.termopen(yazi_cmd, {
    on_exit = function()
      if api.nvim_win_is_valid(infos.winid) then
        api.nvim_win_close(infos.winid, true)
        infos.winid = nil
        open_file(open, opt)
      end
      end_options()
    end,
  })
  vim.cmd('startinsert') -- 直接进入终端插入模式，jk 立即可用
end

return { yazi = yazi }
