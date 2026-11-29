# plugins/config/

一个文件配一个插件，`../init.lua` 自动遍历（**加文件即生效，不用登记**）。

命名：文件名 = 仓库名去掉 `.nvim` / `.cmp`。
例外：`colorizer` ↔ `nvim-colorizer.lua`，`treesitter` ↔ `nvim-treesitter`，
`blink` ↔ `blink.cmp`，`notify` ↔ `nvim-notify`，`image` ↔ `3rd/image.nvim`，
`mason` ↔ `mason.nvim` + `mason-lspconfig.nvim`（两者合一个文件）。

**不要在这里 require 另一个插件的配置**：加载顺序是文件名字典序，不确定。
需要跨插件协作就放到 `lua/util/` 或入口模块里。

mason 与 mason-lspconfig 必须写在同一文件：字典序里 `mason-lspconfig.lua` 会排在 `mason.lua`
**之前**（`-` < `.`），拆开会 setup 顺序错误。
