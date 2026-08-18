-- 零插件环绕（surround）：可视模式 S 添加环绕，普通模式 cs 修改环绕
local getsurround = require("tool.依赖.取环绕")

local function feedkeys(keys, mode)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, true, true), mode, true)
end

local keys = {
  ["("] = { st = "(", ed = ")" },
  ["["] = { st = "[", ed = "]" },
  ["{"] = { st = "{", ed = "}" },
  ["<"] = { st = "<", ed = ">" },

  [")"] = { st = "( ", ed = " )" },
  ["]"] = { st = "[ ", ed = " ]" },
  ["}"] = { st = "{ ", ed = " }" },
  [">"] = { st = "< ", ed = " >" },

  ['"'] = { st = '"', ed = '"' },
  ["'"] = { st = "'", ed = "'" },
  ["`"] = { st = "``", ed = "`" },
}

--- 给文本行首尾添加环绕字符
---@param lines table 文本行
---@param char string 环绕字符
---@return table 添加后的行
local function add_surround_chars_to_lines(lines, char)
  local st = keys[char] and keys[char].st or char
  local ed = keys[char] and keys[char].ed or char
  lines[1] = st .. lines[1]
  lines[#lines] = lines[#lines] .. ed
  return lines
end

--- 读取一个按键字符
---@return table { ok: boolean, char: string }
local function getchar()
  local ok, char = pcall(vim.fn.getcharstr)
  if char == "\x1b" then
    ok = false
  end
  return { ok, char }
end

--- 判断位置是否以中文开头（中文占 3 字节，列偏移需修正）
---@param lnum integer
---@param cnum integer
---@return boolean
local function check_zh(lnum, cnum)
  return (vim.fn.getline(lnum):sub(cnum):find("[\227-\233\128-\191]") == 1)
end

--- 可视模式添加环绕字符
local function add_surround()
  local Char = getchar()
  -- 未输入字符或按了 Esc 则取消
  if not Char[1] then
    feedkeys("<ESC>", "n")
    return
  end

  local char = Char[2]
  local sl, sr, el, er = getsurround.visual() -- 获取可视选区

  if vim.fn.mode() == "V" then -- 行可视模式：扩展到整行
    sr, er = vim.fn.indent(sl) + 1, string.len(vim.fn.getline(el))
  end

  if check_zh(el, er) then -- 结束位置是中文：列号后移 2
    er = er + 2
  end

  -- 给选区添加成对字符
  if sl == el then
    local line = vim.fn.getline(sl)
    local line_mid = string.sub(line, sr, er)
    line_mid = add_surround_chars_to_lines({ line_mid }, char)[1]
    vim.fn.setline(
      sl,
      (sr == 1 and "" or string.sub(line, 1, sr - 1))
        .. line_mid
        .. (er == #line and "" or string.sub(line, er + 1))
    )
  else
    local lines, linee = vim.fn.getline(sl), vim.fn.getline(el)
    local lines_mid, linee_mid = string.sub(lines, sr), string.sub(linee, 1, er)
    local line = add_surround_chars_to_lines({ lines_mid, linee_mid }, char)
    lines_mid, linee_mid = line[1], line[#line]
    vim.fn.setline(sl, (sr == 1 and "" or string.sub(lines, 1, sr - 1)) .. lines_mid)
    vim.fn.setline(el, linee_mid .. (er == #linee and "" or string.sub(linee, er + 1)))
  end

  feedkeys("<ESC>", "n")
end

--- 修改环绕字符（cs：先输入原字符，再输入新字符）
local function change_surround()
  -- 输入要被替换的字符
  local Char = getchar()
  if not Char[1] then
    return
  end

  local char_odd = Char[2]
  -- 输入替换后的字符
  Char = getchar()
  if not Char[1] then
    return
  end
  local char_new = getsurround.surround_char[getsurround.get_surround_char_index(Char[2])]
  local pos = getsurround.get_surround(char_odd)
  vim.api.nvim_buf_set_text(0, pos[1] - 1, pos[2] - 1, pos[1] - 1, pos[2], { char_new[1] })
  vim.api.nvim_buf_set_text(0, pos[3] - 1, pos[4] - 1, pos[3] - 1, pos[4], { char_new[2] })
end

return {
  add_surround = add_surround,
  change_surround = change_surround,
}
