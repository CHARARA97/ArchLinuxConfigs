---- 大文件优化 -----------------------------------------------------------------------------------
---- 复刻自 snacks.bigfile：按文件大小 / 平均行长判定为 bigfile，然后只关掉「重量级」功能，
---- 语法高亮保留（异步恢复原始 filetype），避免大文件打开就卡住。
---- 阈值与 snacks 默认一致：1.5MB 或平均行长 > 1000（minified 文件）。

local SIZE_LIMIT        = 1.5 * 1024 * 1024
local LINE_LENGTH_LIMIT = 1000

vim.filetype.add( {
        pattern = {
                [".*"] = {
                        function( path, buf )
                                if not path or not buf or vim.bo[buf].filetype == "bigfile" then return end
                                if path ~= vim.fs.normalize( vim.api.nvim_buf_get_name( buf ) ) then return end
                                local size = vim.fn.getfsize( path )
                                if size <= 0 then return end
                                if size > SIZE_LIMIT then return "bigfile" end
                                local lines = vim.api.nvim_buf_line_count( buf )
                                return ( size - lines ) / lines > LINE_LENGTH_LIMIT and "bigfile" or nil
                        end,
                },
        },
} )

vim.api.nvim_create_autocmd( "FileType", {
        group   = vim.api.nvim_create_augroup( "UserBigfile", { clear = true } ),
        pattern = "bigfile",
        callback = function( ev )
                local path = vim.fn.fnamemodify( vim.api.nvim_buf_get_name( ev.buf ), ":p:~:." )
                vim.notify( ("大文件 %s：已关闭括号匹配 / 折叠 / statuscolumn / 补全"):format( path ),
                        vim.log.levels.WARN )

                local ft = vim.filetype.match( { buf = ev.buf } ) or ""
                vim.api.nvim_buf_call( ev.buf, function()
                        if vim.fn.exists( ":NoMatchParen" ) ~= 0 then vim.cmd( "NoMatchParen" ) end
                        vim.wo.foldmethod   = "manual"
                        vim.wo.statuscolumn = ""
                        vim.wo.conceallevel = 0
                        vim.b.completion    = false   -- blink.cmp 读这个变量决定是否启用
                end )

                ---- 异步恢复语法高亮（filetype 现在是 bigfile，syntax 已经丢了）------------------
                vim.schedule( function()
                        if vim.api.nvim_buf_is_valid( ev.buf ) and ft ~= "" then
                                vim.bo[ev.buf].syntax = ft
                        end
                end )
        end,
} )
