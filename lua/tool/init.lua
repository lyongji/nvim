-- ===
-- === 终端（多实例）
-- ===
local term = require("tool.terminal")
local pair = require("tool.配对")
local map = vim.keymap.set
-- 创建用户命令
vim.api.nvim_create_user_command('TermToggle', function()
  term.toggle()
end, { desc = '打开/关闭浮动终端' })

vim.api.nvim_create_user_command('TermPos', function()
  term.cycle_layout()
end, { desc = '切换终端布局位置' })

-- 绑定快捷键
map({ 'n', 't' }, '<A-d>', function() term.toggle() end, { desc = '打开/关闭浮动终端' })
map({ 'n', 't' }, '<A-s>', function() term.cycle_layout() end, { desc = '切换终端布局' })
-- 终端内快捷键：退出、多终端管理
map('t', '<C-q>', '<C-\\><C-n>', { desc = '退出终端插入模式' })
map('t', '<Esc>', '<C-\\><C-n>', { desc = '退出终端插入模式' })
map('t', '<C-a>', function() term.new() end, { desc = '新建终端' })
map('t', '<C-n>', function() term.prev() end, { desc = '上一个终端' })
map('t', '<C-p>', function() term.next() end, { desc = '下一个终端' })
map('t', '<C-d>', function() term.delete() end, { desc = '删除终端' })
map('t', '<C-r>', function() term.right() end, { desc = '终端移到右侧' })

-- ===
-- === 环绕 / 快速替换 / 词反转 / 运行代码 / yazi / 工具
-- ===

-- 环绕（surround）：可视模式 S 添加环绕，cs 修改环绕
map('v', 'S', function() require('tool.环绕').add_surround() end, { desc = '添加环绕符' })
map('n', 'cs', function() require('tool.环绕').change_surround() end, { desc = '修改环绕符' })

-- 快速替换
map({ 'n', 'x' }, '<leader>ss', function() require('tool.快速替换').quick_substitute() end, { desc = '快速替换' })

-- 词反转
map('n', '<leader>iw', function() require('tool.词反转').invert_word() end, { desc = '反转词' })

-- 运行代码（F5/F10 已让位给调试键位）
map('n', '<F6>', function() require('tool.运行代码').running(false) end, { desc = '运行代码（右侧栏）' })
map('n', '<F7>', function() require('tool.运行代码').running(true) end, { desc = '运行代码（居中）' })

-- Yazi 文件管理器（替代 netrw 文件树）
map('n', '<leader>e', function() require('tool.文件管理器').yazi('edit') end, { desc = 'Yazi 文件树' })
map('n', '<leader>E', function() require('tool.文件管理器').yazi('edit', nil, true) end, { desc = 'Yazi 文件树（工作目录）' })
map('n', '<leader>ra', function() require('tool.文件管理器').yazi('edit') end, { desc = 'Yazi 打开文件' })
map('n', '<leader>rh', function() require('tool.文件管理器').yazi('vsplit', 'left') end, { desc = 'Yazi 左分屏打开' })
map('n', '<leader>rj', function() require('tool.文件管理器').yazi('split', 'down') end, { desc = 'Yazi 下分屏打开' })
map('n', '<leader>rk', function() require('tool.文件管理器').yazi('split', 'up') end, { desc = 'Yazi 上分屏打开' })
map('n', '<leader>rl', function() require('tool.文件管理器').yazi('vsplit', 'right') end, { desc = 'Yazi 右分屏打开' })

-- 制表符转空格
map('n', '<leader>ts', function() require('tool.制表符转空格').tab_to_space() end, { desc = '制表符转空格' })

-- 切换到文件目录
map('n', '<leader>cd', function() require('tool.切换目录').chdir() end, { desc = '切换到文件目录' })

-- ===
-- === 快速修复列表
-- ===
local qf = require('tool.快速修复列表')
  -- 导航      j/k  ↑/↓       上下移动
  --           C-d/C-u         翻页（±10）
  --           gg / G          首项 / 末项
  --
  -- 打开      Enter / o       跳转并关闭
  --           s               水平分屏打开
  --           v               垂直分屏打开
  --
  -- 预览      p               预览（不关闭）
  --           Tab / S-Tab     逐项预览
  --
  -- 编辑      dd              删除当前条目
  --           C               清空整个列表
  --
  -- 其他      L               右侧 ↔ 底部
  --           R               刷新列表
  --           q / Esc         关闭
-- ── 切换列表 ──
map('n', '<leader>xq', qf.toggle_qf,                            { desc = '快速修复列表' })

-- ── 导航 ──
map('n', '[q', function() qf.navigate('prev') end,        { desc = '上个快速修复项' })
map('n', ']q', function() qf.navigate('next') end,        { desc = '下个快速修复项' })

-- ── 添加当前位置 ──
map('n', '<leader>xa', qf.add_pos_qf,                            { desc = '标记到快速修复' })

-- ── LSP 诊断 ──
map('n', '<leader>xD', function() qf.diag_qf('all') end,         { desc = '工作区诊断' })


