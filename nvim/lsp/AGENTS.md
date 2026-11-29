# lsp/

**lspconfig 没收录、由本仓库自写**的服务器配置。文件名即服务器名（nvim 自动发现）。

目前只有 `dosini_ls.lua`，它同时必须在 `lua/lsp/init.lua` 的 `LOCAL` 组里登记。

大多数语言**不需要**在这里建文件：lspconfig 自带，改默认值用 `after/lsp/`。
新增前先查：`ls ~/.local/share/nvim/site/pack/core/opt/nvim-lspconfig/lsp | grep <名字>`
