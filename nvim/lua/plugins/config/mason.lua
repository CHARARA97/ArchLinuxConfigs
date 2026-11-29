---- Mason：LSP 服务器的安装器 --------------------------------------------------------------------
---- 职责边界（保持架构清晰的关键）：
----   mason            = 把可执行文件放到 ~/.local/share/nvim/mason/bin 并注入 PATH
----   mason-lspconfig  = 服务器名映射 + 按名单批量安装
----   谁被启用          = 不归这里管，唯一决策点是 lua/lsp/init.lua 的 SERVERS
---- 两个组件写在同一文件：目录是自动遍历的，字典序里 "mason-lspconfig.lua" 会排在 "mason.lua"
---- 之前（'-' < '.'），会让 mason-lspconfig 在 mason 之前 setup 而报错。

local ok_mason, mason = pcall( require, "mason" )
if not ok_mason then
        vim.notify( "[plugins] mason.nvim 未安装，运行 :Syu 下载", vim.log.levels.WARN )
        return
end

mason.setup( {
        ---- 默认值就是 "prepend"：把 mason/bin 放到 PATH 最前面，
        ---- 这样 vim.fn.executable() 和 LSP 启动都能找到 mason 装的可执行文件
        PATH = "prepend",

        ui = {
                border = "rounded",
                icons = {
                        package_installed   = "✓",
                        package_pending     = "➜",
                        package_uninstalled = "✗",
                },
        },
} )

---- mason-lspconfig：只负责装，不负责启用 ---------------------------------------------------------
local ok_mls, mason_lspconfig = pcall( require, "mason-lspconfig" )
if not ok_mls then
        vim.notify( "[plugins] mason-lspconfig.nvim 未安装，mason 仍可用（:Mason）", vim.log.levels.WARN )
        return
end

---- 名单来源：lua/lsp/init.lua 是唯一事实来源，这里不再抄第二份 --------------------------------
local lsp_servers = require( "lsp" )

mason_lspconfig.setup( {
        ---- false：不由 mason 决定启用谁。否则「装了什么」和「SERVERS 名单」会变成两个事实来源，
        ---- 装一个新服务器就偷偷启用，且 smoke / health 的断言会失去意义。
        automatic_enable = false,

        ---- 启动时补齐缺失的服务器（已装的会跳过，开销很小）--------------------------------------
        ---- 首次启动会下载，之后就是一次 stat 检查 -------------------------------------------------
        ensure_installed = lsp_servers.mason,
} )
