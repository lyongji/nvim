# 零插件 Neovim

一个极简、快速的 Neovim 配置，零插件，完全基于 Neovim 0.11+ 原生特性构建。

## 特性

- **原生 LSP** —— 通过 `vim.lsp.enable()` 零配置接入语言服务器
- **模糊查找** —— 用内置 `matchfuzzy()` 实现的 `findfunc`
- **实时搜索** —— 集成 ripgrep，结果进入 quickfix 列表
- **文件树** —— 带简洁快捷键的 `netrw`
- **智能状态栏** —— 自定义状态栏，显示模式、Git 分支、诊断信息和文件类型
- **自动格式化** —— 保存时调用 `stylua`/`prettier`，无外部工具时回退到 LSP




