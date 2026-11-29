---- 注释工具：作者风格的分隔线注释 ----------------------------------------------------------------
---- 供 keymaps 的 <A-c> 使用；注释前缀与目标列宽的取法只此一份实现 -------------------------------

local M = {}

---- 当前 buffer 的注释前缀： "-- %s" → "--" -----------------------------------------------
function M.prefix()
        local cs = vim.bo.commentstring or ""
        if cs == "" then
                cs = vim.filetype.get_option( vim.bo.filetype, "commentstring" ) or "-- %s"
        end
        if cs == "" then cs = "-- %s" end
        local p = cs:match( "^(.-)%%s" )
        return p and vim.trim( p ) or "--"
end

---- 目标列宽：取 colorcolumn 的第二条提示线（默认 100）--------------------------------------------
function M.target_column( default )
        default = default or 100
        local cc = vim.opt.colorcolumn:get()
        if type( cc ) == "table" and #cc > 1 then
                return tonumber( cc[2] ) or default
        elseif type( cc ) == "string" and cc ~= "" then
                local parts = vim.split( cc, "," )
                return tonumber( parts[2] or parts[1] ) or default
        end
        return default
end

---- 空白行 → 生成 "---- " 分隔线并进入插入模式；非空行 → 行尾补横杠到目标列 ----------------
function M.comment_line()
        local p   = M.prefix()
        local col = M.target_column()
        local cur = vim.fn.line( "." )
        local current = vim.fn.getline( "." )

        if current:match( "^%s*$" ) then
                local prefix = p .. "---- "
                vim.api.nvim_buf_set_lines( 0, cur, cur, false, { prefix } )
                vim.api.nvim_win_set_cursor( 0, { cur + 1, #prefix } )
                vim.cmd( "startinsert!" )
                return
        end

        local width = vim.api.nvim_strwidth( current )
        if width < col then
                local new_line = current .. " " .. string.rep( "-", col - width - 1 )
                vim.api.nvim_buf_set_lines( 0, cur - 1, cur, false, { new_line } )
        end
end

return M
