-- === 自动补全插件 (Blink.cmp + 拼音补全) ===

-- blink.cmp：v2 需要 blink.lib + Rust fuzzy 库（cargo build --release）
local P = {
  name = "blink.cmp",
  deps = { "friendly-snippets", "blink.lib" },
  build_cmd = ":lua require('blink.cmp').build():pwait(600000)",
}

-- 拼音补全（pinyin_cmp）：xmake 构建 CLI
local pinyin_build = "xmake build cli"
PackUtils.setup_listener("pinyin_cmp", pinyin_build)
PackUtils.check_health("pinyin_cmp", pinyin_build)

-- 拼音补全配置（provider 注册在下方 blink sources 中）
PackUtils.load({ name = "pinyin_cmp" }, function()
  require("cmp_pinyin").setup({ notation = { "简拼", "自然码双拼" } })
end)

vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter", "LspAttach" }, {
  once = true,
  callback = function()
    PackUtils.load(P, function()
      require("blink.cmp").setup({
        keymap = {
          preset = "none",
          ["<C-x>"] = { "show", "show_documentation", "hide_documentation" }, -- Ctrl+空格：显示补全菜单、显示文档、隐藏文档
          ["<CR>"] = { "accept", "fallback" },                                -- 回车：接受选中项并执行默认操作
          ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },    -- Shift+Tab：上一项、向后跳转片段
          ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },       -- Tab：下一项、向前跳转片段
          ["<C-b>"] = { "scroll_documentation_up", "fallback" },              -- Ctrl+B：向上滚动文档
          ["<C-f>"] = { "scroll_documentation_down", "fallback" },            -- Ctrl+F：向下滚动文档
          ["<C-e>"] = { "snippet_forward", "select_next", "fallback" },       -- Ctrl+E：向前跳转片段、下一项
          ["<C-u>"] = { "snippet_backward", "select_prev", "fallback" },      -- Ctrl+U：向后跳转片段、上一项
        },
        signature = {
          enabled = true, -- 函数签名提示
        },
        completion = {
          documentation = { auto_show = true, auto_show_delay_ms = 0 },
          list = {
            selection = {
              preselect = false,   -- 不自动预选第一项
              auto_insert = false, -- 不自动插入
            },
          },
          menu = {
            border = "single",      -- 菜单边框
            auto_show = true,       -- 自动显示补全菜单
            auto_show_delay_ms = 0, -- 自动显示延迟（毫秒）
          },
        },
        enabled = function()
          return vim.bo.buftype ~= "prompt" and vim.b.completion ~= false
        end,
        appearance = {
          use_nvim_cmp_as_default = true,
          nerd_font_variant = "mono",
        },
        sources = {
          default = { "buffer", "lsp", "path", "snippets", "pinyin" },
          providers = {
            pinyin = {
              name = "pinyin",
              module = "cmp_pinyin.blink",
              score_offset = -3,
            },
            buffer = { score_offset = 5 },
            path = { score_offset = 3 },
            lsp = { score_offset = 2 },
            snippets = { score_offset = 1 },
          },
        },
      })
    end)
  end,
})
