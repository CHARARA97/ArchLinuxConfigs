---- lua_ls 的差异配置 ----------------------------------------------------------------------------
---- 其余（cmd / filetypes / root_markers / 默认 settings）都由 nvim-lspconfig 提供 ---------------
---- 放在 after/ 下才能盖住插件的默认值（合并优先级：lsp/ < after/lsp/ < vim.lsp.config）--------
return {
        settings = {
                Lua = {
                        runtime     = { version = "LuaJIT" },
                        diagnostics = { globals = { "vim" } },
                },
        },

        ---- workspace.library 必须等所有插件进入 runtimepath 之后再算：以前在 config 阶段快照，
        ---- 那时 vim.pack.add 还没执行，只能拿到基础目录，写本配置时插件 API 补不出来 -----------
        before_init = function( _, config )
                local Lua = config.settings.Lua
                Lua.workspace = Lua.workspace or {}
                Lua.workspace.library = vim.api.nvim_get_runtime_file( "", true )
        end,
}
