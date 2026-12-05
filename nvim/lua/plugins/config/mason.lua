-- Mason：LSP 服务器安装器。
-- 职责边界：
--   mason            把可执行文件放进 mason/bin 并注入 PATH
--   mason-lspconfig  服务器名映射 + 按名单批量安装
--   启用谁           不归这里管，唯一决策点是 lua/lsp/init.lua 的 SERVERS
--
-- 两个组件写在同一文件：plugins/config/ 按文件名字典序加载，"mason-lspconfig.lua"
-- 会排在 "mason.lua" 之前（'-' < '.'），拆开会先 setup mason-lspconfig 而报错。

local mason = require( "mason" )
mason.setup( {
        -- 默认值就是 prepend：把 mason/bin 放到 PATH 最前面，
        -- 让 vim.fn.executable() 和 LSP 启动都能找到 mason 装的可执行文件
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

-- mason-lspconfig：只负责装，不负责启用
local mason_lspconfig = require( "mason-lspconfig" )
local lsp_servers = require( "lsp" )   -- 名单唯一来源是 lua/lsp/init.lua

mason_lspconfig.setup( {
        -- false：不让 mason 决定启用谁。否则「装了什么」和「SERVERS 名单」变成两个事实来源，
        -- 装一个新服务器就会被偷偷启用，smoke / health 的断言也失去意义。
        automatic_enable = false,
        -- 启动时补齐缺失的服务器：已装的只做一次 stat 检查，首次会下载
        ensure_installed = lsp_servers.mason,
} )
