-- 一键运行代码：按文件类型选择编译/解释命令，在浮动终端中运行
local win = require("tool.依赖.window")
local api = vim.api
local infos = {}

-- 浏览器（html 预览用）
_G.browser = _G.browser or "chromium"

-- 运行命令配置：$filename 当前文件名，$runfile 去掉扩展名的文件名
local config = {
  ["c"] = {
    command = {
      'gcc "$filename" -o "$runfile"',
      './"$runfile"',
      'rm -f "$runfile"',
    },
  },
  ["cpp"] = {
    command = {
      'g++ "$filename" -std=c++17 -O2 -g -Wall -o "$runfile"',
      './"$runfile"',
      'rm -rf "$runfile"',
    },
  },
  ["rust"] = {
    command = {
      'rustc "$filename"',
      './"$runfile"',
      'rm -rf "$runfile"',
    },
  },
  ["python"] = {
    command = 'python3 "$filename"',
  },
  ["lua"] = {
    command = 'luajit "$filename"',
  },
  ["sh"] = {
    command = 'bash "$filename"',
  },
  ["html"] = {
    command = "live-server --browser=" .. _G.browser,
    modus = "job",
  },
}

--- 获取当前文件类型的运行命令与模式
---@return table { command: string, modus: string }
local function get_commands()
  local filetype = vim.bo.filetype
  local filename = vim.fn.expand("%")
  local runfile = vim.fn.expand("%<")

  local opt = config[filetype]
  if not opt then
    return nil
  end

  local command = opt.command
  if type(command) == "table" then
    local tmp = ""
    for i, val in ipairs(command) do
      tmp = tmp .. (i ~= 1 and " && " or "") .. val
    end
    command = tmp
  end
  command = string.gsub(command, "$filename", filename)
  command = string.gsub(command, "$runfile", runfile)

  return { command = command, modus = opt.modus }
end

--- 创建浮动终端窗口运行命令
---@param command string 要执行的命令
---@param center boolean 居中还是右侧
local function running_window(command, center)
  local float_opt = {
    width = center and 0.8 or -0.25,
    height = center and 0.8 or 0.9,
    relative = "editor",
    title = " 代码运行 ",
    row = center and "c" or "t",
    col = center and "c" or "r",
  }

  infos.bufnr, infos.winid = win.new_float(float_opt, true, true):wininfo()

  api.nvim_create_autocmd("WinClosed", {
    buffer = infos.bufnr,
    callback = function()
      if infos.winid and api.nvim_win_is_valid(infos.winid) then
        api.nvim_win_close(infos.winid, true)
        api.nvim_buf_delete(infos.bufnr, { force = true })
        infos.winid = nil
      end
    end,
  })

  vim.cmd.term(command)
end

--- 运行当前文件
---@param center boolean true=居中大窗口，false=右侧栏
local function running(center)
  vim.cmd("w")

  local workpath = vim.fn.getcwd()
  vim.cmd("silent! lcd %:p:h") -- 切到文件目录，相对路径才能解析

  local opt = get_commands()
  if opt then
    if opt.modus == "job" then
      vim.fn.jobstart(opt.command)
    else
      running_window(opt.command, center)
    end
  else
    vim.notify("该文件类型未配置运行命令: " .. vim.bo.filetype, vim.log.levels.WARN)
  end

  vim.cmd("silent! lcd " .. workpath)
end

return { running = running }
