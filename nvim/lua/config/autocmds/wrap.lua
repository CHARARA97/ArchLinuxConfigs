-- 软换行：默认关闭，只有正文类文件打开
-- 为什么不能只靠 lua/config/options.lua 里的 opt.wrap = false：
-- 'wrap' 是**窗口**选项。打开过 txt / markdown 之后，那个窗口的 wrap 变成 true 并一直保持，
-- 再切到 .cpp / .json 时会继续软换行 —— 全局默认只在新建窗口时起作用。
-- 所以这里在每次 FileType 时显式重置；需要软换行的类型跳过。
local WRAP_FILETYPES = {
        text     = true,   -- .txt
        markdown = true,   -- .md
        gitcommit = true,  -- commit message：长行需要折行才看得清
}

vim.api.nvim_create_autocmd( "FileType", {
        group    = vim.api.nvim_create_augroup( "UserWrapDefault", { clear = true } ),
        callback = function( args )
                if WRAP_FILETYPES[vim.bo[args.buf].filetype] then return end
                vim.wo.wrap = false
        end,
} )
