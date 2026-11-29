---- 运行代码（code_runner.nvim）----------------------------------------------------------------
local km = vim.keymap.set

km( 'n', '<leader>rr', ':RunCode<CR>',    { desc = '根据文件类型运行代码' } )
km( 'n', '<leader>rf', ':RunFile<CR>',    { desc = '运行当前文件' } )
km( 'n', '<leader>rp', ':RunProject<CR>', { desc = '运行当前项目' } )
km( 'n', '<leader>rc', ':RunClose<CR>',   { desc = '关闭运行窗口' } )
