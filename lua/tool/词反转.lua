-- 词反转：在逻辑反义词之间切换（true↔false、and↔or、==↔!= 等）
local api = vim.api
local get_visual_pos = require("tool.依赖.取环绕").visual

local default_word_map = {
  ["true"] = "false",
  ["True"] = "False",
  ["TRUE"] = "FALSE",
  ["false"] = "true",
  ["False"] = "True",
  ["FALSE"] = "TRUE",
  ["yes"] = "no",
  ["Yes"] = "No",
  ["YES"] = "NO",
  ["no"] = "yes",
  ["No"] = "Yes",
  ["NO"] = "YES",
  ["on"] = "off",
  ["On"] = "Off",
  ["ON"] = "OFF",
  ["off"] = "on",
  ["Off"] = "On",
  ["OFF"] = "ON",
  ["max"] = "min",
  ["Max"] = "Min",
  ["MAX"] = "MIN",
  ["min"] = "max",
  ["Min"] = "Max",
  ["MIN"] = "MAX",
  ["and"] = "or",
  ["And"] = "Or",
  ["AND"] = "OR",
  ["or"] = "and",
  ["Or"] = "And",
  ["OR"] = "AND",
  ["+"] = "-",
  ["+="] = "-=",
  ["-"] = "+",
  ["-="] = "+=",
  ["<"] = ">",
  [">"] = "<",
  ["=="] = "!=",
  ["!="] = "==",
  ["<="] = ">=",
  [">="] = "<=",
  ["&"] = "|",
  ["&&"] = "||",
  ["&="] = "|=",
  ["|"] = "&",
  ["||"] = "&&",
  ["|="] = "&=",
}

--- 获取当前文件类型的反转映射（含语言特例）
---@return table
local function get_word_map()
  local special_map = {}
  if vim.bo.filetype == "lua" then
    special_map = {
      ["=="] = "~=",
      ["~="] = "==",
    }
  end
  return vim.tbl_extend("force", default_word_map, special_map)
end

--- 获取光标处单词及其位置
---@return string old_word 原词
---@return integer sr 起始列
---@return integer er 结束列
local function get_cursor_word_pos()
  vim.cmd("normal! viw")
  local _, sr, _, er = get_visual_pos()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<esc>", true, false, true), "n", false)
  local word = string.sub(api.nvim_get_current_line(), sr, er)
  return word, sr, er
end

--- 替换行内指定区间的文本
---@param sr integer 起始列
---@param er integer 结束列
---@param word string 新词
local function change_line(sr, er, word)
  local line = api.nvim_get_current_line()
  local line_front = string.sub(line, 1, sr - 1)
  local line_back = string.sub(line, er + 1)
  api.nvim_set_current_line(line_front .. word .. line_back)
end

--- 反转光标处单词
local function invert_word()
  local cursor = api.nvim_win_get_cursor(0)
  local old_word, sr, er = get_cursor_word_pos()
  local word_map = get_word_map()

  if word_map[old_word] then
    change_line(sr, er, word_map[old_word])
  else
    vim.notify("不支持反转的词: " .. old_word, vim.log.levels.INFO)
  end
  api.nvim_win_set_cursor(0, cursor)
end

return { invert_word = invert_word }
