# 原生优先 Neovim

一个极简、快速的 Neovim 配置：核心功能（LSP、搜索、状态栏、文件树、工具集）基于 Neovim 0.11+ 原生特性构建，仅以 `vim.pack` 管理少量精选插件（主题、标签栏、通知、缩进线、fzf 搜索、大纲、键位提示）。

## 特性

- **原生 LSP** —— 通过 `vim.lsp.enable()` 零配置接入语言服务器
- **fzf 搜索** —— fzf-lua 全家桶：文件/文本/缓冲区/符号/最近文件/历史
- **实时搜索** —— 集成 ripgrep，结果进入 quickfix 列表
- **文件树** —— 浮动窗口内打开 yazi，选中文件后按方向打开
- **智能状态栏** —— 自定义状态栏，显示模式、Git 分支、诊断信息和文件类型
- **自动格式化** —— 保存时调用 `stylua`/`prettier`，无外部工具时回退到 LSP
- **插件管理** —— `vim.pack` 原生插件引擎（`:PackUpdate` / `:PackStatus`）

## 参考链接

- [nvim-treesitter README](https://github.com/nvim-treesitter/nvim-treesitter/blob/main/README.md) —— 本配置不使用该插件，高亮解析基于原生 `vim.treesitter`（解析器在 `parser/` 目录）；该文档用于查询解析器支持列表与用法

## 插件（`lua/pack/`）

| 插件 | 用途 |
| --- | --- |
| dracula.nvim | 主题 |
| bufferline.nvim | 顶部标签栏 |
| mini.notify / mini.indentscope | 通知弹窗 / 缩进指示线 |
| fzf-lua | 搜索全家桶 |
| outline.nvim | 代码大纲 |
| which-key.nvim | 键位提示 |
| nvim-dap | 调试（F5/F9/F10-F12 + `<leader>du`/`dc`） |
| xmake.nvim | xmake 构建集成 |

## 快捷键

见 [快捷键.md](快捷键.md)。
