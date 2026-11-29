---- 文件 / 目录 ----------------------------------------------------------------------------------
local km    = vim.keymap.set
local paths = require( "util.paths" )

km( 'n', '<leader>w', ':w<CR>',                  { desc = 'Write' } )
km( 'n', '<leader>q', ':q<CR>',                  { desc = 'Quit' } )

---- 文件树 / 大纲 --------------------------------------------------------------------------------
km( 'n', '<leader>e', '<cmd>Neotree toggle<CR>', { desc = '切换 Neo-tree 显示状态' } )
km( 'n', '<leader>a', '<cmd>AerialToggle<CR>',   { desc = '打开代码大纲' } )
km( 'n', '-',         '<cmd>Oil<CR>',            { desc = '使用 Oil 打开当前目录' } )

---- 常用目录（路径集中在 util/paths.lua）---------------------------------------------------------
km( 'n', '<leader>cf', function() paths.cd( paths.config ) end,   { desc = '打开配置文件夹' } )
km( 'n', '<leader>nv', function() paths.cd( paths.nvim ) end,     { desc = '打开 NeoVim 配置' } )
km( 'n', '<leader>te', function() paths.cd( paths.tests ) end,    { desc = '打开tests文件夹' } )
km( 'n', '<leader>ob', function() paths.cd( paths.obsidian ) end, { desc = '打开 Obsidian 仓库' } )

---- Quickfix 窗口开关 ---------------------------------------------------------------------------
km( 'n', '<leader>fq', function() require( "util.quickfix" ).toggle() end,
        { desc = '切换 Quickfix 窗口开关状态' } )
