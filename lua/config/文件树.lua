-- ============================================================================
-- 文件树（netrw）配置
-- ============================================================================

-- ── netrw 全局设置 ──
vim.g.netrw_liststyle = 3 -- 树状视图
vim.g.netrw_banner = 0 -- 隐藏顶部横幅
vim.g.netrw_winsize = 25 -- 固定左侧分栏宽度
vim.g.netrw_browse_split = 0 -- 在上一个窗口中打开文件
vim.g.netrw_altfile = 1 -- 保持备用文件正确

-- ── 快捷键：开关文件树 ──
vim.keymap.set("n", "<leader>e", ":Lexplore<cr>", { silent = true, desc = "打开/关闭文件树" })

-- ============================================================================
-- 覆盖 netrw 内置的 `%`（新建文件）
--
-- netrw 内置的 `%` 会在 netrw 窗口自身打开新文件，而不是遵守
-- `netrw_browse_split`。这里覆盖它，改为在上一个窗口中打开。
-- ============================================================================

--- 拼接 netrw 当前目录与用户输入的文件名
---@param fname string 文件名
---@return string 完整路径
local function get_path(fname)
  local dir = vim.b.netrw_curdir or vim.fn.getcwd()
  return dir .. "/" .. fname
end

--- 创建文件（或目录），并在上一个窗口中打开新文件
---@param path string 完整路径
---@param is_dir boolean 是否为目录（以 / 结尾）
local function create_entry(path, is_dir)
  if is_dir then
    vim.fn.mkdir(path, "p")
    vim.notify("已创建目录: " .. path, vim.log.levels.INFO)
    vim.cmd("edit") -- 刷新 netrw 窗口显示
    return
  end

  local f = io.open(path, "w")
  if not f then
    vim.notify("创建失败: " .. path, vim.log.levels.ERROR)
    return
  end
  f:close()
  vim.notify("已创建: " .. path, vim.log.levels.INFO)

  -- 在上一个窗口（而非 netrw 窗口）中打开新文件
  local escaped = vim.fn.fnameescape(path)
  if vim.fn.winnr("#") == 0 then
    vim.cmd("edit " .. escaped)
  else
    vim.cmd("wincmd p")
    vim.cmd("edit " .. escaped)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "netrw",
  callback = function()
    vim.keymap.set("n", "%", function()
      local fname = vim.fn.input("新建文件/目录名: ")
      if fname == "" then
        return
      end

      local path = get_path(fname)
      if vim.fn.filereadable(path) == 1 or vim.fn.isdirectory(path) == 1 then
        vim.notify("已存在同名文件或目录: " .. fname, vim.log.levels.WARN)
        return
      end

      -- 以 / 结尾视为目录
      create_entry(path, fname:match("/$") ~= nil)
    end, { buffer = true, silent = true, noremap = true, desc = "在上一个窗口中创建文件" })
  end,
})
