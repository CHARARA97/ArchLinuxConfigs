-- 窗口 / 标签页
local km = vim.keymap.set

-- 分屏
km( 'n', '<leader>sv', '<C-w>v', { desc = '垂直分屏' } )
km( 'n', '<leader>sh', '<C-w>s', { desc = '水平分屏' } )
km( 'n', '<leader>se', '<C-w>=', { desc = '使所有窗口等宽等高' } )
km( 'n', '<leader>sx', '<C-w>c', { desc = '关闭当前窗口' } )

-- 标签页
km( 'n', '<leader>gn', ':tabnew<CR>',   { desc = '新建标签页' } )
km( 'n', '<leader>gq', ':tabclose<CR>', { desc = '关闭当前标签页' } )
km( 'n', '<leader>gh', 'gT',            { desc = '切换到前一个标签页' } )
km( 'n', '<leader>gl', 'gt',            { desc = '切换到后一个标签页' } )

-- 跨窗口移动 / 缩放（原生 <C-w> 系列）
km( 'n', '<C-h>', '<C-w>h', { desc = '移动到左侧窗口' } )
km( 'n', '<C-j>', '<C-w>j', { desc = '移动到下方窗口' } )
km( 'n', '<C-k>', '<C-w>k', { desc = '移动到上方窗口' } )
km( 'n', '<C-l>', '<C-w>l', { desc = '移动到右侧窗口' } )

km( 'n', '<A-S-h>', '<C-w><', { desc = '减小窗口宽度' } )
km( 'n', '<A-S-l>', '<C-w>>', { desc = '增加窗口宽度' } )
km( 'n', '<A-S-j>', '<C-w>-', { desc = '减小窗口高度' } )
km( 'n', '<A-S-k>', '<C-w>+', { desc = '增加窗口高度' } )
