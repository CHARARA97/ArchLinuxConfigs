---- 括号内补空格 ---------------------------------------------------------------------------------
---- 用法：光标停在 ( aaa ) 的内容上，按 <C-9> → ( aaa )；自动识别最内层括号 ---------------------

local M = {}

---- 向后扫描找最近的未闭合 "("，再向前找配对的 ")"；返回 {{open_line, open_col}, {close_line, close_col}}
local function find_bracket_pair()
        local cur   = vim.api.nvim_win_get_cursor( 0 )
        local cline = cur[1]
        local ccol  = cur[2] + 1   -- nvim_win_get_cursor 的 col 是 0-indexed，sub 需要 1-indexed
        local all   = vim.api.nvim_buf_get_lines( 0, 0, -1, false )
        local n     = #all

        local open_line, open_col, depth = nil, nil, 0
        for line = cline, 1, -1 do
                local txt   = all[line] or ""
                local start = ( line == cline ) and ccol or #txt
                local pos   = start
                while pos >= 1 do
                        local ch = txt:sub( pos, pos )
                        if ch == ")" then
                                depth = depth + 1
                        elseif ch == "(" then
                                if depth == 0 then
                                        open_line, open_col = line, pos
                                        break
                                end
                                depth = depth - 1
                        end
                        pos = pos - 1
                end
                if open_line then break end
        end
        if not open_line then return nil end

        local close_line, close_col
        depth = 0
        for line = open_line, n do
                local txt   = all[line] or ""
                local start = ( line == open_line ) and ( open_col + 1 ) or 1
                for pos = start, #txt do
                        local ch = txt:sub( pos, pos )
                        if ch == "(" then
                                depth = depth + 1
                        elseif ch == ")" then
                                if depth == 0 then
                                        close_line, close_col = line, pos
                                        break
                                end
                                depth = depth - 1
                        end
                end
                if close_line then break end
        end
        if not close_line then return nil end

        ---- 光标必须落在括号内部
        if cline < open_line or cline > close_line
                or ( cline == open_line and ccol <= open_col )
                or ( cline == close_line and ccol >= close_col ) then
                return nil
        end

        return { { open_line, open_col }, { close_line, close_col } }
end

function M.pad()
        local pair = find_bracket_pair()
        if not pair then
                vim.notify( "光标不在括号内", vim.log.levels.WARN )
                return
        end

        local open, close = pair[1], pair[2]
        if open[1] == close[1] then
                local line = vim.fn.getline( open[1] )
                vim.fn.setline( open[1],
                        line:sub( 1, open[2] ) .. " "
                        .. line:sub( open[2] + 1, close[2] - 1 ) .. " "
                        .. line:sub( close[2] ) )
        else
                local ol = vim.fn.getline( open[1] )
                local cl = vim.fn.getline( close[1] )
                vim.fn.setline( open[1], ol:sub( 1, open[2] ) .. " " .. ol:sub( open[2] + 1 ) )
                vim.fn.setline( close[1], cl:sub( 1, close[2] - 1 ) .. " " .. cl:sub( close[2] ) )
        end
end

return M
