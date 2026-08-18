-- 零插件自动配对：插入/命令行模式自动补全括号、引号，退格成对删除，回车在括号内换行
local M = {}

local keys = {
  ["("] = { close = true, pair = "()" },
  ["["] = { close = true, pair = "[]" },
  ["{"] = { close = true, pair = "{}" },

  [")"] = { close = false, pair = "()" },
  ["]"] = { close = false, pair = "[]" },
  ["}"] = { close = false, pair = "{}" },

  ['"'] = { close = true, pair = '""' },
  ["'"] = { close = true, pair = "''" },
  ["`"] = { close = true, pair = "``" },

  ["<cr>"] = {},
  ["<bs>"] = {},
}

--- 获取光标（或命令行光标）处的字符对
---@param mode string 模式：insert / command
---@return string
local function get_pair(mode)
  local line = mode == "insert" and vim.api.nvim_get_current_line() or "_" .. vim.fn.getcmdline()
  local col = mode == "insert" and vim.api.nvim_win_get_cursor(0)[2] or vim.fn.getcmdpos()
  return line:sub(col, col + 1)
end

--- 判断是否为成对字符
---@param pair string
---@return boolean
local function is_pair(pair)
  for _, val in pairs(keys) do
    if pair == val.pair then
      return true
    end
  end
  return false
end

--- 计算按键的替换结果
---@param key string 按键
---@param val table { close: boolean, pair: string }
---@param mode string 模式
---@return string
local function update_pairs(key, val, mode)
  local pair = get_pair(mode)

  -- 在空括号内回车：展开为两行
  if key == "<cr>" and mode == "insert" and is_pair(pair) then
    return "<cr><c-o>O"
  elseif key == "<bs>" and is_pair(pair) then
    -- 成对删除（光标在配对符之间时退格同时删掉右括号）
    return "<bs><del>"
  elseif val.close then
    -- 输入左括号：补全右括号并回到中间
    return val.pair .. "<Left>"
  end

  return key
end

--- 注册配对映射（懒加载入口）
function M.setup()
  for key, val in pairs(keys) do
    vim.keymap.set("i", key, function()
      return update_pairs(key, val, "insert")
    end, { noremap = true, expr = true })
    vim.keymap.set("c", key, function()
      return update_pairs(key, val, "command")
    end, { noremap = true, expr = true })
  end
end

-- 进入插入/命令行模式时注册（once 懒加载）
vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter" }, {
  once = true,
  callback = function()
    M.setup()
  end,
})

return M
