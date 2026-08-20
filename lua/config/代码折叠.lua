-- =========================================================================
-- 原生代码折叠
-- 按 Treesitter AST 节点精确折叠（函数/块各自成折叠，zc 收起整个函数）
-- =========================================================================

vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- 自定义折叠行显示：第一行内容 + 折叠行数（如 " 󰁂 12行 "）
-- foldtext 返回 List = overlay 虚拟文本（Neovim 0.10+），每段可单独设高亮组：
--   内容用 Normal（不灰），"󰁂 N行" 提示用 Keyword（dracula 粉色）
-- 注：foldtext 在 sandbox 中求值，v:lua.require(模块) 会被拒，故用纯 vimscript 表达式
vim.o.foldtext = [=[ [[getline(v:foldstart), 'Normal'], [' 󰁂 ' . (v:foldend - v:foldstart) . '行', 'Keyword']] ]=]

-- 折叠用法：原生键位 zc/zo/za/zM/zR 即可（expr+treesitter 下按 AST 精确折叠，zc 收当前函数）
