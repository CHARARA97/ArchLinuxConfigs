---- 视图持久化：折叠开合 + 光标位置 + 局部折叠选项 -----------------------------------------------
---- 离开缓冲区时存成视图，下次打开同名文件自动恢复；视图文件在 'viewdir'（~/.local/state/nvim/view）
---- 注意：状态按行号保存，在折叠区上方增删大量行后可能错位（Vim 机制限制）------------------------

vim.api.nvim_create_autocmd( "BufWinLeave", {
        pattern = "*",
        command = "silent! mkview",
        desc    = "保存当前缓冲区的视图（含折叠状态）",
} )

vim.api.nvim_create_autocmd( "BufWinEnter", {
        pattern = "*",
        command = "silent! loadview",
        desc    = "恢复当前缓冲区的视图（含折叠状态）",
} )
