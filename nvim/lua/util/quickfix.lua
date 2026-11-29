---- Quickfix 窗口开关 ---------------------------------------------------------------------------

local M = {}

---- 已开则关，未开则 copen ------------------------------------------------------------------------
function M.toggle()
        for _, win in ipairs( vim.api.nvim_list_wins() ) do
                local buf = vim.api.nvim_win_get_buf( win )
                if vim.bo[buf].filetype == "qf" then
                        vim.api.nvim_win_close( win, true )
                        return
                end
        end
        vim.cmd( "copen" )
end

return M
