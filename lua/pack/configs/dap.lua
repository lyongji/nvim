-- 调试：nvim-dap
-- 适配器（adapter）按需在 :lua 或项目配置里注册，例如
--   require("dap").adapters.cppdbg = { id = "cppdbg", type = "executable", command = "/path/to/cpptools" }
local P = {
	name = "nvim-dap",
}

PackUtils.load(P, function()
	require("dap")

	local map = function(keys, fn, desc)
		vim.keymap.set("n", keys, fn, { desc = "调试：" .. desc })
	end

	map("<F5>", function()
		require("dap").continue()
	end, "继续/启动")
	map("<F9>", function()
		require("dap").toggle_breakpoint()
	end, "切换断点")
	map("<F10>", function()
		require("dap").step_over()
	end, "单步跳过")
	map("<F11>", function()
		require("dap").step_into()
	end, "单步进入")
	map("<F12>", function()
		require("dap").step_out()
	end, "单步跳出")
	map("<leader>du", function()
		require("dap").terminate()
	end, "终止调试")
	map("<leader>dc", function()
		require("dap").run_to_cursor()
	end, "运行到光标")
end)