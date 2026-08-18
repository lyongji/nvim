-- 节点查看：显示光标处的 Treesitter 节点类型（调试语法高亮用）
--- 显示光标处的 Treesitter 节点
local function get_node()
  local node = vim.treesitter.get_node()
  if node then
    vim.notify("节点: " .. node:type(), vim.log.levels.INFO)
  else
    vim.notify("光标处无 Treesitter 节点", vim.log.levels.WARN)
  end
end

--- 显示光标处的捕获（captures）
local function get_cap_node()
  local cap_node = vim.treesitter.get_captures_at_cursor(0)
  vim.notify(vim.inspect(cap_node))
end

--- 操作入口
---@param opt? string "cap" 显示捕获，否则显示节点
local function operate(opt)
  if opt == "cap" then
    get_cap_node()
  else
    get_node()
  end
end

return { operate = operate }
