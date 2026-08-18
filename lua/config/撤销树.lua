-- ============================================================================
-- 撤销树（Neovim 0.12 内置插件 nvim.undotree）
--
-- 用法：<leader>uu 打开/关闭
--   j/k 等任意移动   预览各撤销状态（光标所在节点即时生效）
--   <CR>             确认回退到当前节点，关闭窗口
--   q / <Esc>        取消：恢复打开前的状态，关闭窗口
-- ============================================================================
local M = {}

--- 在源缓冲区中执行撤销跳转（撤销树窗口里 undo 作用于源缓冲区）
---@param bufnr integer 源缓冲区
---@param seq integer 撤销序列号
local function apply_undo(bufnr, seq)
  vim.api.nvim_buf_call(bufnr, function()
    vim.cmd.undo { seq, mods = { silent = true } }
  end)
end

--- 打开/关闭撤销树
function M.toggle()
  vim.cmd.packadd("nvim.undotree") -- 加载 0.12 内置插件
  local src_buf = vim.api.nvim_get_current_buf()

  -- 已打开则直接关闭（内容已随预览应用，保持现状）
  local open_win = vim.b[src_buf].nvim_undotree
  if open_win and vim.api.nvim_win_is_valid(open_win) then
    vim.api.nvim_win_close(open_win, true)
    return
  end

  -- 记录基线序列号，供"取消"时恢复
  local base_seq = vim.fn.undotree().seq_cur

  require("undotree").open({
    command = "40vnew", -- 左侧 40 列分栏
    title = function(bufnr)
      local name = vim.api.nvim_buf_get_name(bufnr)
      return "撤销树: " .. vim.fn.fnamemodify(name, ":t")
    end,
  })

  -- open() 之后当前窗口即撤销树窗口
  local win = vim.api.nvim_get_current_win()
  local tree_buf = vim.api.nvim_win_get_buf(win)

  -- 显示美化：展开全部折叠、隐藏行号与符号列
  vim.wo[win].foldlevel = 99
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"

  -- 回车：确认回退到当前节点（预览时已应用），关闭窗口
  vim.keymap.set("n", "<CR>", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = tree_buf, desc = "确认回退到当前步骤" })

  -- q / Esc：取消，恢复打开前的状态
  local function cancel()
    pcall(apply_undo, src_buf, base_seq) -- 预览切过分支时可能失败，静默忽略
    vim.api.nvim_win_close(win, true)
  end
  vim.keymap.set("n", "q", cancel, { buffer = tree_buf, desc = "取消并恢复" })
  vim.keymap.set("n", "<Esc>", cancel, { buffer = tree_buf, desc = "取消并恢复" })
end

return M
