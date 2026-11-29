---- 搜索 / 诊断 ----------------------------------------------------------------------------------
local km = vim.keymap.set

---- Telescope ------------------------------------------------------------------------------------
km( 'n', '<leader>ff', '<cmd>Telescope find_files<CR>', { desc = '查找文件' } )
km( 'n', '<leader>fg', '<cmd>Telescope live_grep<CR>',  { desc = '全文搜索' } )
km( 'n', '<leader>fb', '<cmd>Telescope buffers<CR>',    { desc = '切换缓冲区' } )
km( 'n', '<leader>fh', '<cmd>Telescope help_tags<CR>',  { desc = '帮助标签' } )

---- 诊断（与 LSP 无关的通用入口，LspAttach 里不再重复定义）-------------------------------------
km( 'n', '<leader>dl', vim.diagnostic.open_float, { desc = '显示诊断浮动窗口' } )
km( 'n', '<leader>dq', vim.diagnostic.setqflist,  { desc = '诊断信息载入Quickfix列表' } )
km( 'n', '[d',         vim.diagnostic.goto_prev,  { desc = '上一个诊断' } )
km( 'n', ']d',         vim.diagnostic.goto_next,  { desc = '下一个诊断' } )

---- 取消搜索高亮 ---------------------------------------------------------------------------------
km( 'n', '<leader>nh', '<cmd>nohl<CR>', { desc = '取消高亮' } )
