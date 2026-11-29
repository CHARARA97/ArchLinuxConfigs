---- 常用目录 -------------------------------------------------------------------------------------
---- 路径只写一次；keymaps 里用 paths.cd( paths.tests )，换机器只改这里 ---------------------------

local M = {
        config   = "~/.config",
        nvim     = "~/.config/nvim",
        tests    = "~/tests",
        obsidian = "~/Documents/Obsidian/CHARARA97",
}

function M.cd( path )
        vim.cmd.cd( path )
end

return M
