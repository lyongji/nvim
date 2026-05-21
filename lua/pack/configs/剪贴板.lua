-- 剪贴板增强
local P = { name = "yanky.nvim" }

-- ============================================================================
-- 剪贴板（OSC 52 协议，适用于远程环境）
-- ============================================================================
local function paste_from_unnamed()
  local content = vim.fn.getreg("")
  local lines = vim.split(content, "\n", { plain = true })
  local regtype = vim.fn.getregtype(""):sub(1, 1)
  return { lines, regtype }
end

vim.g.clipboard = {
  name = "OSC 52",
  copy = {
    ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
    ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
  },
  paste = {
    ["+"] = paste_from_unnamed,
    ["*"] = paste_from_unnamed,
  },
}

-- 复制后同步到系统剪贴板（OSC 52 发送到终端）
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    local ev = vim.v.event
    if ev.operator == "y" and ev.regname == "" then
      vim.fn.setreg("+", ev.regcontents, ev.regtype)
    end
    -- 注意：高亮交给 yanky 处理，这里不再重复设置
  end,
})

-- ============================================================================
-- yanky.nvim
-- ============================================================================
PackUtils.load(P, function()
  require("yanky").setup({
    ring = {
      history_length = 100,
      storage = "shada",
      -- 同步编号寄存器 1-9，方便用 "1p "2p 等访问历史
      sync_with_numbered_registers = true,
      cancel_event = "update",
      ignore_registers = { "_" },
      -- 循环历史时同步更新寄存器内容
      update_register_on_cycle = true,
      -- 自动移除 Windows 回车符
      permanent_wrapper = require("yanky.wrappers").remove_carriage_return,
    },
    system_clipboard = {
      -- OSC 52 环境下由 autocmd 手动同步，关闭 yanky 的自动同步避免冲突
      sync_with_ring = false,
    },
    highlight = {
      on_put = true,
      on_yank = true,
      timer = 500,
    },
    preserve_cursor_position = {
      enabled = true,
    },
  })

  -- =========================================================================
  -- 核心映射（必须，否则 yanky 不生效）
  -- =========================================================================
  local map = vim.keymap.set

  -- 复制：保持光标位置
  map({ "n", "x" }, "y", "<Plug>(YankyYank)", { desc = "复制（保持光标位置）" })

  -- 粘贴：接入 yanky 历史环
  map({ "n", "x" }, "p", "<Plug>(YankyPutAfter)", { desc = "粘贴到光标后" })
  map({ "n", "x" }, "P", "<Plug>(YankyPutBefore)", { desc = "粘贴到光标前" })
  map({ "n", "x" }, "gp", "<Plug>(YankyGPutAfter)", { desc = "粘贴到光标后（光标留在末尾）" })
  map({ "n", "x" }, "gP", "<Plug>(YankyGPutBefore)", { desc = "粘贴到光标前（光标留在末尾）" })

  -- 历史循环：粘贴后按 <C-p>/<C-n> 切换历史条目
  map("n", "<C-p>", "<Plug>(YankyPreviousEntry)", { desc = "上一条剪贴历史" })
  map("n", "<C-n>", "<Plug>(YankyNextEntry)", { desc = "下一条剪贴历史" })

  -- =========================================================================
  -- 缩进粘贴
  -- =========================================================================
  map("n", "]p", "<Plug>(YankyPutIndentAfterLinewise)", { desc = "缩进粘贴到下方" })
  map("n", "[p", "<Plug>(YankyPutIndentBeforeLinewise)", { desc = "缩进粘贴到上方" })
  map("n", "]P", "<Plug>(YankyPutIndentAfterLinewise)", { desc = "缩进粘贴到下方" })
  map("n", "[P", "<Plug>(YankyPutIndentBeforeLinewise)", { desc = "缩进粘贴到上方" })

  -- =========================================================================
  -- 移位粘贴
  -- =========================================================================
  map("n", ">p", "<Plug>(YankyPutIndentAfterShiftRight)", { desc = "粘贴并右移缩进" })
  map("n", "<p", "<Plug>(YankyPutIndentAfterShiftLeft)", { desc = "粘贴并左移缩进" })
  map("n", ">P", "<Plug>(YankyPutIndentBeforeShiftRight)", { desc = "粘贴到上方并右移缩进" })
  map("n", "<P", "<Plug>(YankyPutIndentBeforeShiftLeft)", { desc = "粘贴到上方并左移缩进" })

  -- =========================================================================
  -- 过滤粘贴（自动格式化）
  -- =========================================================================
  map("n", "=p", "<Plug>(YankyPutAfterFilter)", { desc = "粘贴并自动格式化" })
  map("n", "=P", "<Plug>(YankyPutBeforeFilter)", { desc = "粘贴到上方并自动格式化" })
end)
