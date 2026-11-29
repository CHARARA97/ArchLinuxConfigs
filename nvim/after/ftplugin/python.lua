---- Python：4 空格缩进 ---------------------------------------------------------------------------
---- 以前写在全局 FileType/BufWinEnter autocmd 的 else 分支里，会和 ftplugin 打架并每次开窗重算 -----
vim.bo.tabstop     = 4
vim.bo.shiftwidth  = 4
vim.bo.softtabstop = 4
