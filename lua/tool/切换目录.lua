-- 切换目录：切换到当前文件所在目录
--- 切换工作目录到当前文件目录
---@param silent boolean 是否静默（不显示提示）
local function chdir(silent)
  vim.cmd("silent! lcd %:p:h")
  if silent then
    return
  end
  vim.notify("从: " .. vim.fn.getcwd() .. "\n到: " .. vim.fn.expand("%:p:h"))
end

return { chdir = chdir }
