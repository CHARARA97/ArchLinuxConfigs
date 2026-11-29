---- 窗口 / 标签页 --------------------------------------------------------------------------------
local km = vim.keymap.set

---- 分屏 -----------------------------------------------------------------------------------------
km( 'n', '<leader>sv', '<C-w>v', { desc = '垂直分屏' } )
km( 'n', '<leader>sh', '<C-w>s', { desc = '水平分屏' } )
km( 'n', '<leader>se', '<C-w>=', { desc = '使所有窗口等宽等高' } )
km( 'n', '<leader>sx', '<C-w>c', { desc = '关闭当前窗口' } )

---- 标签页 ---------------------------------------------------------------------------------------
km( 'n', '<leader>gn', ':tabnew<CR>',   { desc = '新建标签页' } )
km( 'n', '<leader>gq', ':tabclose<CR>', { desc = '关闭当前标签页' } )
km( 'n', '<leader>gh', 'gT',            { desc = '切换到前一个标签页' } )
km( 'n', '<leader>gl', 'gt',            { desc = '切换到后一个标签页' } )

---- 跨窗口移动 / 交换 / 缩放（依赖 smart-splits）------------------------------------------------
---- 唯一一处顶层 require 插件的地方：拿不到时只丢这一组键，不影响其他键位 -----------------------
local ok, splt = pcall( require, "smart-splits" )
if not ok then
        vim.notify( "[keymaps] smart-splits 不可用，窗口移动键未设置", vim.log.levels.WARN )
        return
end

km( 'n', '<C-h>', splt.move_cursor_left,  { desc = '移动到左侧窗口/面板' } )
km( 'n', '<C-j>', splt.move_cursor_down,  { desc = '移动到下方窗口/面板' } )
km( 'n', '<C-k>', splt.move_cursor_up,    { desc = '移动到上方窗口/面板' } )
km( 'n', '<C-l>', splt.move_cursor_right, { desc = '移动到右侧窗口/面板' } )

km( 'n', '<leader>swh', splt.swap_buf_left,  { desc = '与左侧窗口交换内容' } )
km( 'n', '<leader>swj', splt.swap_buf_down,  { desc = '与下方窗口交换内容' } )
km( 'n', '<leader>swk', splt.swap_buf_up,    { desc = '与上方窗口交换内容' } )
km( 'n', '<leader>swl', splt.swap_buf_right, { desc = '与右侧窗口交换内容' } )

km( 'n', '<A-S-k>', splt.resize_up,    { desc = '增加窗口高度' } )
km( 'n', '<A-S-j>', splt.resize_down,  { desc = '减小窗口高度' } )
km( 'n', '<A-S-h>', splt.resize_left,  { desc = '减小窗口宽度' } )
km( 'n', '<A-S-l>', splt.resize_right, { desc = '增加窗口宽度' } )
