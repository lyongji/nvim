if vim.b.did_my_ftplugin then
  return
end
vim.b.did_my_ftplugin = true -- 防止重复加载

-- nim_langserver 未安装，先禁用（避免启动报错）
-- 安装后取消注释：nimble install nimlangserver
-- vim.lsp.enable("nim_langserver")
