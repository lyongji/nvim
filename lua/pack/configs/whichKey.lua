-- 快捷键表
local P = {
  name = "which-key.nvim",
}

PackUtils.load(P, function()
  require("which-key").setup({
    ---@type false | "classic" | "modern" | "helix"
    preset = "modern", -- 预设主题风格
    spec = {
      { "<leader>f", group = "文件查找", icon = "󰈞 " },
      { "<leader>b", group = "缓冲区", icon = "󰅩 " },
      { "<leader>c", group = "代码/LSP", icon = "󰗀 " },
      { "<leader>s", group = "搜索/分屏", icon = "󰭎 " },
      { "<leader>x", group = "诊断/列表", icon = "󰌶 " },
      { "<leader>q", group = "退出", icon = "󰩈 " },
      { "<leader>w", group = "保存", icon = "󰖲 " },
      { "<leader>e", group = "文件树", icon = "󰉓 " },
      { "<leader>u", group = "撤销", icon = "󰕍 " },
      { "<leader>n", group = "通知", icon = "󰂚 " },
      { "<leader>t", group = "工具", icon = "󰛓 " },
      { "<leader>r", group = "文件管理", icon = "󰝰 " },
      { "<leader>d", group = "诊断列表", icon = "󰒡 " },
      { "<leader>g", group = "LSP 符号", icon = "󰌘 " },
    },
  })
end)
