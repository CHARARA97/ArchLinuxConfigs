-- 括号内补空格
-- 光标停在 (内容) 的任意位置，按下后变成 ( 内容 )；已经带空格时不再重复插入（幂等）
-- 用 Vim 内置的 searchpairpos() 找配对括号，不用自己逐字符扫描和数嵌套
local M = {}

--- 找光标所在的最内层配对括号
---@return integer[]|nil open  {line, col} 1-based
---@return integer[]|nil close {line, col} 1-based
local function find_pair()
        local pos = vim.api.nvim_win_get_cursor( 0 )

        -- 注意：vim.fn.searchpairpos() 返回的是单个 table {lnum, col}，不是两个值
        -- 它从光标「之前」开始找，所以光标正好压在括号上时要单独处理
        local under = vim.fn.getline( pos[1] ):sub( pos[2] + 1, pos[2] + 1 )
        local open
        if under == "(" then
                open = { pos[1], pos[2] + 1 }
        else
                open = vim.fn.searchpairpos( "(", "", ")", "bnW" )
        end
        if open[1] == 0 then
                vim.api.nvim_win_set_cursor( 0, pos )
                return nil
        end

        -- 从那个 "(" 向后找与它配对的 ")"
        vim.fn.cursor( open[1], open[2] )
        local close = vim.fn.searchpairpos( "(", "", ")", "nW" )
        vim.api.nvim_win_set_cursor( 0, pos )
        if close[1] == 0 then return nil end

        return open, close
end

function M.pad()
        local open, close = find_pair()
        if not open then
                vim.notify( "光标不在括号内", vim.log.levels.WARN )
                return
        end

        local buf   = vim.api.nvim_get_current_buf()
        local lines = vim.api.nvim_buf_get_lines( buf, 0, -1, false )

        -- 空括号 ()：一对括号紧挨着，一个空格同时满足两边，插一次就够
        if open[1] == close[1] and close[2] - open[2] == 1 then
                if ( lines[open[1]] or "" ):sub( open[2] + 1, open[2] + 1 ) ~= " " then
                        vim.api.nvim_buf_set_text( buf, open[1] - 1, open[2], open[1] - 1, open[2], { " " } )
                end
                return
        end

        -- 幂等判断：( 后面、) 前面已经是空格时跳过
        local need_open  = ( lines[open[1]] or "" ):sub( open[2] + 1, open[2] + 1 ) ~= " "
        local need_close = ( lines[close[1]] or "" ):sub( close[2] - 1, close[2] - 1 ) ~= " "

        -- 从后往前插入，避免前一次插入把后一次的列号顶偏
        if need_close then
                vim.api.nvim_buf_set_text( buf, close[1] - 1, close[2] - 1, close[1] - 1, close[2] - 1, { " " } )
        end
        if need_open then
                vim.api.nvim_buf_set_text( buf, open[1] - 1, open[2], open[1] - 1, open[2], { " " } )
        end
end

return M
