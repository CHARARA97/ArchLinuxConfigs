-- LSP 编排：启用名单 + 通用 attach 行为 + clangd 特例。
-- 服务器默认值来自 nvim-lspconfig，本仓库只写差异：
--   lsp/dosini_ls.lua      lspconfig 没收录的服务器
--   after/lsp/lua_ls.lua   Lua 的 settings 与 workspace.library
--   after/lsp/bashls.lua   让 bashls 也接 zsh
-- 合并优先级 lsp/ < after/lsp/ < vim.lsp.config()，所以覆盖默认值只能放 after/lsp/。

local km = vim.keymap.set

-- 启用名单
-- 装了 lspconfig 后 runtimepath 上有 400+ 份 lsp/*.lua，自动发现会全开，必须显式挑。
-- 按「谁来装」分三组，选错会报错（尤其是把自写的塞进 MASON）。

-- MASON：lspconfig 收录且 mason 有包，由 ensure_installed 自动装
-- 只有 lspconfig 认识的名字能进这里，mason-lspconfig 要靠名字反查 mason 包名
local MASON = {
        "rust_analyzer", "lua_ls", "pyright", "intelephense", "ts_ls",
        "bashls",
        "html", "cssls", "jsonls", "yamlls", "lemminx",
        "marksman", "taplo", "sqlls", "vimls",
}

-- LOCAL：本仓库 lsp/ 下自写的，lspconfig 与 mason 都不认识
-- 不能进 MASON，否则 mason-lspconfig 每次启动警告名字无效
local LOCAL = { "dosini_ls" }

-- SYSTEM：用系统包管理器装，这里只登记不自动装
-- clangd 必须跟项目和系统 LLVM 版本对齐，不能让 mason 再放一份在 PATH 最前面
-- jdtls / omnisharp 会拖 JDK / .NET 运行时，按需手动装
local SYSTEM = { "clangd", "jdtls", "omnisharp" }

local SERVERS = {}
vim.list_extend( SERVERS, MASON )
vim.list_extend( SERVERS, LOCAL )
vim.list_extend( SERVERS, SYSTEM )
vim.lsp.enable( SERVERS )

-- clangd 私有方法：头文件 <-> 源文件
-- 用它是因为 textDocument/implementation 对 C/C++ 只在虚函数上有结果，普通函数返回空，
-- 无法做「任意位置的声明/定义互跳」。
-- 不放在 after/lsp/clangd.lua 的 on_attach：那会整体覆盖 lspconfig 的 on_attach，
-- 连带丢掉它注册的 :LspClangdSwitchSourceHeader / :LspClangdShowSymbolInfo。
local function clangd_switch_source_header( bufnr )
        vim.lsp.buf_request( bufnr, "textDocument/switchSourceHeader",
                { uri = vim.uri_from_bufnr( bufnr ) },
                function( _, result )
                        if not result then
                                vim.notify( "clangd: 没找到对应的头文件/源文件", vim.log.levels.WARN )
                                return
                        end
                        vim.cmd.edit( vim.fn.fnameescape( vim.uri_to_fname( result ) ) )
                end )
end

-- 通用 attach 行为
vim.api.nvim_create_autocmd( "LspAttach", {
        group = vim.api.nvim_create_augroup( "UserLspAttach", { clear = true } ),
        callback = function( args )
                local client = vim.lsp.get_client_by_id( args.data.client_id )
                if not client then return end

                -- 补全交给 blink.cmp（见 plugins/config/blink.lua），这里不启用内置补全

                local opts = { buffer = args.buf }

                -- nvim 0.12 已内置：gra gra代码动作 / gri 实现 / grn 重命名 / grr 引用 /
                -- grt 类型定义 / grx codelens / gO 文档符号 / K 悬停 / <C-s> 签名 / gq 格式化
                -- WARNING: gr 是官方保留前缀。不要单独映射 gr，否则 gra/grn/grr 都变成
                --          有歧义的前缀，按完 gr 要等 timeoutlen 才决定走哪条。
                -- 这里只补内置没有的两个。

                if client:supports_method( "textDocument/definition" ) then
                        km( "n", "gd", vim.lsp.buf.definition, opts )
                end
                if client:supports_method( "textDocument/declaration" ) then
                        km( "n", "gD", vim.lsp.buf.declaration, opts )
                end

                -- grr：查引用，并把符号名设为搜索模式。
                -- 效果：quickfix 里按 <CR> 跳到任意一个引用后，那个文件里同名的都会高亮，
                -- 和 <leader>fg 选中后的体验一致（\V 保证按字面量匹配）。
                km( "n", "grr", function()
                        local word = vim.fn.expand( "<cword>" )
                        vim.lsp.buf.references( nil, {
                                on_list = function( list )
                                        vim.fn.setqflist( {}, " ", list )
                                        vim.cmd( "botright copen" )
                                        if word ~= "" then
                                                vim.fn.setreg( "/", "\\V" .. word:gsub( "\\", "\\\\" ) )
                                                vim.o.hlsearch = true
                                        end
                                end,
                        } )
                end, { buffer = args.buf, desc = "查找引用（跳转后高亮同名符号）" } )

                -- K：优先用 pretty_hover（它自己发请求并渲染窗口），不可用时回退内置。
                -- 覆盖 nvim 0.12 自带的 buffer-local K 映射。
                km( "n", "K", function()
                        local ok_ph, ph = pcall( require, "pretty_hover" )
                        if ok_ph then
                                ph.hover()
                        else
                                vim.lsp.buf.hover()
                        end
                end, { buffer = args.buf, desc = "悬浮文档（pretty_hover）" } )

                -- clangd 专属：头文件 <-> 源文件
                if client.name == "clangd" then
                        km( "n", "<leader>gs", function() clangd_switch_source_header( args.buf ) end,
                                { buffer = args.buf, desc = "clangd: 头文件/源文件切换" } )
                end
        end,
} )

-- 导出给 :checkhealth user 与 plugins/config/mason.lua 用，避免手抄第二份名单
return { servers = SERVERS, mason = MASON, local_servers = LOCAL, system = SYSTEM }
