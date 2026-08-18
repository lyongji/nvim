-- 快速替换：可视选区或光标词，智能选择分隔符执行 :s 替换
local get_surround = require("tool.依赖.取环绕")
local pchar = { "/", "#" }

--- 退出可视模式
local function exit_visual()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
end

--- 检查旧词/新词是否为空
---@param oldword string
---@param newword string
---@return boolean
local function check(oldword, newword)
  if oldword == "" or newword == "" then
    exit_visual()
    return true
  end
  return false
end

--- 交互输入旧词与新词，自动选择分隔符
---@param oldword? string 已选中的旧词（可视模式传入）
---@return string oldword
---@return string newword
---@return string char 分隔符
local function input_str(oldword)
  if not oldword then
    oldword = vim.fn.input("要替换的文本: ")
  end
  local newword = vim.fn.input("替换为: ")
  local char = "/"
  local vis = true
  -- 优先使用内容中不存在的字符做分隔符，避免转义
  for _, c in ipairs(pchar) do
    if oldword:find(c) == nil and newword:find(c) == nil then
      char = c
      vis = false
      break
    end
  end
  if vis then
    char = vim.fn.input("输入分隔符: ")
  end
  return oldword, newword, char
end

--- 快速替换主入口
local function quick_substitute()
  local getpos = get_surround.visual
  local oldword, newword, char
  if vim.fn.mode() == "v" or vim.fn.mode() == "V" then
    local sl, sr, el, er = getpos()
    local cmd_opt = ""

    if sl == el then -- 单行选区：替换选中文本
      oldword, newword, char = input_str(vim.fn.getline(sl):sub(sr, er))
      cmd_opt = string.format(":s%s%s%s%s%sg", char, oldword, char, newword, char)
    else -- 多行选区：限定行范围替换
      oldword, newword, char = input_str()
      cmd_opt = string.format(":%d,%ds%s%s%s%s%sg", sl, el, char, oldword, char, newword, char)
    end

    if check(oldword, newword) then
      return
    end

    vim.cmd(cmd_opt)
    exit_visual()
  end
  vim.cmd("noh")
end

return { quick_substitute = quick_substitute }
