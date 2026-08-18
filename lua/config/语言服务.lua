-- 语言服务器（LSP）
-- lsp/ 目录下的配置文件会被自动发现；这里启用需要的服务器
-- nim_langserver 未启用：需先安装（nimble install nimlangserver）
vim.lsp.enable({ "lua_ls", "clangd", "pyright" })

-- =========================================================================
-- 诊断显示
-- =========================================================================
vim.diagnostic.config({ virtual_text = true })
vim.diagnostic.config({
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "✘",
			[vim.diagnostic.severity.WARN] = "▲",
			[vim.diagnostic.severity.HINT] = "›",
			[vim.diagnostic.severity.INFO] = "»",
		},
	},
})

-- =========================================================================
-- LSP 快捷键（不依赖插件）
-- =========================================================================
local map = vim.keymap.set

-- 文档与跳转
map("n", "<leader>ch", vim.lsp.buf.hover, { desc = "悬停文档" })
map("n", "gd", vim.lsp.buf.definition, { desc = "跳转到定义" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "跳转到声明" })
map("n", "go", vim.lsp.buf.type_definition, { desc = "跳转到类型定义" })
-- 重构
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "变量重命名" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "代码操作（修复建议）" })

-- 诊断导航跳转
local diagnostic_goto = function(next, severity)
	return function()
		vim.diagnostic.jump({
			count = (next and 1 or -1) * vim.v.count1,
			severity = severity and vim.diagnostic.severity[severity] or nil,
			float = true,
		})
	end
end
map("n", "]d", diagnostic_goto(true), { desc = "下个诊断" })
map("n", "[d", diagnostic_goto(false), { desc = "上个诊断" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "下个错误" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "上个错误" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "下个警告" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "上个警告" })

-- 函数首尾跳转
local function jump_to_function(to_end)
	local params = { textDocument = vim.lsp.util.make_text_document_params() }
	local responses = vim.lsp.buf_request_sync(0, "textDocument/documentSymbol", params, 1000)
	if not responses then return end
	local line = vim.api.nvim_win_get_cursor(0)[1] - 1
	local function find_symbol(symbols)
		for _, s in ipairs(symbols) do
			local range = s.range or (s.location and s.location.range)
			if range and line >= range.start.line and line <= range["end"].line then
				if s.children then
					local child = find_symbol(s.children)
					if child then return child end
				end
				return s
			end
		end
	end
	for _, resp in pairs(responses) do
		local sym = find_symbol(resp.result or {})
		if sym and sym.range then
			local target = to_end and sym.range["end"].line or sym.range.start.line
			vim.api.nvim_win_set_cursor(0, { target + 1, 0 })
			return
		end
	end
end
map("n", "[f", function() jump_to_function(false) end, { desc = "跳到函数头" })
map("n", "]f", function() jump_to_function(true) end, { desc = "跳到函数尾" })

-- 内联提示（inlay hints）切换
map("n", "<leader>ci", function()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "切换内联提示" })

-- 当前文件诊断 → 快速修复列表
map("n", "<leader>d", function()
	vim.diagnostic.setqflist()
	vim.cmd("copen")
end, { silent = true, desc = "诊断列表" })

-- =========================================================================
-- 补全与 LSP 附加
-- =========================================================================
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client ~= nil and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end
	end,
})

vim.cmd("set completeopt+=noselect")
