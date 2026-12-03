---- LSP 入口 -------------------------------------------------------------------------------------
---- 服务器默认值来自 nvim-lspconfig（纯数据包，配置在它自己的 lsp/ 目录），本仓库只写差异：
----   lsp/dosini_ls.lua     —— lspconfig 没收录的服务器
----   after/lsp/lua_ls.lua  —— Lua 的 settings 与 workspace.library
----   after/lsp/bashls.lua  —— 让 bashls 也接 zsh
---- 定制必须放 after/lsp/：合并优先级是 lsp/ < after/lsp/ < vim.lsp.config()，只有 after 能盖住插件默认值。

local km = vim.keymap.set

---- 启用名单 -------------------------------------------------------------------------------------
---- 装了 lspconfig 之后 runtimepath 上有 400+ 份 lsp/*.lua，自动发现即启用会把它们全开，
---- 所以这里必须显式挑。按「谁来装」分成两组，这是本文件唯一的职责扩展点。

---- MASON：lspconfig 收录、mason 能装的，交给 mason 自动安装 ------------------------------------
---- 注意：只有 lspconfig 认识的服务器名才能进这张表（mason-lspconfig 要靠名字查 mason 包名）
local MASON = {
        ---- 编译 / 脚本语言 ---------------------------------------------------------------------
        "rust_analyzer", "lua_ls", "pyright", "intelephense", "ts_ls",
        ---- Shell -------------------------------------------------------------------------------
        "bashls",
        ---- Web 前端 ----------------------------------------------------------------------------
        "html", "cssls", "jsonls", "yamlls", "lemminx",
        ---- 配置 / 标记 / 数据 ------------------------------------------------------------------
        "marksman", "taplo", "sqlls", "vimls",
}

---- LOCAL：本仓库 lsp/ 下自写的配置，lspconfig 与 mason 都不认识 -------------------------------
---- 放这里不会被写进 mason 的 ensure_installed（否则 mason-lspconfig 会警告名字无效），
---- 需要什么二进制自己装：dosini_ls → dosini-lsp
local LOCAL = { "dosini_ls" }

---- SYSTEM：用系统包管理器装 --------------------------------------------------------------------
---- clangd 必须跟项目和系统 LLVM 版本对齐，不能让 mason 再放一份在 PATH 最前面；
---- jdtls / omnisharp 会拖 JDK / .NET 运行时，按需手动装，这里只登记不自动装。
local SYSTEM = { "clangd", "jdtls", "omnisharp" }

local SERVERS = {}
vim.list_extend( SERVERS, MASON )
vim.list_extend( SERVERS, LOCAL )
vim.list_extend( SERVERS, SYSTEM )
vim.lsp.enable( SERVERS )

---- clangd 专属：头文件 <-> 源文件 ---------------------------------------------------------------
---- 用它的私有方法 textDocument/switchSourceHeader：textDocument/implementation 对 C/C++ 实测
---- 恒返回空（按 gri 只会提示 No locations found），且这个私有方法不带行号，只落到对端文件开头。
---- 放在这里而不是 after/lsp/clangd.lua 的 on_attach：那会整体覆盖 lspconfig 的 on_attach，
---- 连带丢掉它注册的 :LspClangdSwitchSourceHeader / :LspClangdShowSymbolInfo。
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

---- 通用 attach 行为 -----------------------------------------------------------------------------
vim.api.nvim_create_autocmd( "LspAttach", {
        group = vim.api.nvim_create_augroup( "UserLspAttach", { clear = true } ),
        callback = function( args )
                local client = vim.lsp.get_client_by_id( args.data.client_id )
                if not client then return end

                ---- 补全交给 blink.cmp（见 lua/plugins/config/blink.lua），这里不再启用内置补全 -----

                local opts = { buffer = args.buf }

                ---- Neovim 0.12 已内置：gra(代码动作) gri(实现) grn(重命名) grr(引用) grt(类型定义)
                ----                     grx(codelens) gO(文档符号) K(悬停) <C-s>(签名) gq(格式化)
                ---- 注意 gr 是官方保留前缀，不要再把 gr 单个映射成某个动作，否则 gra/grn/grr
                ---- 都会变成有歧义的前缀（按完 gr 要等 timeoutlen 才决定走哪条）。
                ---- 这里只补内置没有的两个 --------------------------------------------------------
                if client:supports_method( "textDocument/definition" ) then
                        km( "n", "gd", vim.lsp.buf.definition, opts )
                end
                if client:supports_method( "textDocument/declaration" ) then
                        km( "n", "gD", vim.lsp.buf.declaration, opts )
                end

                if client.name == "clangd" then
                ---- grr：查找引用，并把符号名设为搜索模式 -----------------------------------------
                ---- 效果：quickfix 里按 <CR> 跳到任意一个引用后，那个文件里同名的都会高亮，
                ---- 和 <leader>fg 选中后的体验一致（\V 保证按字面量匹配）。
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

                ---- K：优先用 pretty_hover 重排（它自己发请求并渲染窗口），不可用时回退内置 --
                ---- 注意：nvim 0.12 本来就有 buffer-local 的 K -> vim.lsp.buf.hover，这里覆盖它。
                km( "n", "K", function()
                        local ok_ph, ph = pcall( require, "pretty_hover" )
                        if ok_ph then
                                ph.hover()
                        else
                                vim.lsp.buf.hover()
                        end
                end, { buffer = args.buf, desc = "悬浮文档（pretty_hover）" } )

                km( "n", "<leader>gs", function() clangd_switch_source_header( args.buf ) end,
                                { buffer = args.buf, desc = "clangd: 头文件/源文件切换" } )
                end
        end,
} )

---- 导出给 :checkhealth user 与 lua/plugins/config/mason.lua 用，别再手抄第二份名单 ---------------
return { servers = SERVERS, mason = MASON, local_servers = LOCAL, system = SYSTEM }
