---- 编辑动作 ------------------------------------------------------------------------------------
local km = vim.keymap.set

---- 快速跳转（行首/行尾/文件首/文件尾）-----------------------------------------------------------
km( 'n', '<leader>h', '0',  { desc = '跳转至行首' } )
km( 'n', '<leader>l', '$',  { desc = '跳转至行尾' } )
km( 'n', '<leader>k', 'gg', { desc = '跳转至文件首' } )
km( 'n', '<leader>j', 'G',  { desc = '跳转至文件尾' } )
km( 'n', '<S-h>',     '{',  { desc = 'Goto next space line' } )
km( 'n', '<S-l>',     '}',  { desc = 'Goto previous space line' } )
km( 'v', '<S-h>',     '{',  { desc = 'Goto next space line' } )
km( 'v', '<S-l>',     '}',  { desc = 'Goto previous space line' } )

---- 整行 / 整段移动 ------------------------------------------------------------------------------
km( 'n', '<A-j>', ':m .+1<CR>==',     { desc = 'Move line down' } )
km( 'n', '<A-k>', ':m .-2<CR>==',     { desc = 'Move line up' } )
km( 'v', '<A-j>', ":m '>+1<CR>gv=gv", { desc = 'Move selected lines down' } )
km( 'v', '<A-k>', ":m '<-2<CR>gv=gv", { desc = 'Move selected lines up' } )

---- 注释 / 括号 ----------------------------------------------------------------------------------
km( "n", "<A-c>", function() require( "util.comment" ).comment_line() end,
        { desc = "生成注释行 //----... 并进入替换" } )
km( "i", "<A-c>", '<C-o>:lua require("util.comment").comment_line()<CR>',
        { desc = "插入模式下生成注释行" } )
km( 'n', '<C-9>', function() require( "util.brackets" ).pad() end, { desc = "括号内加空格" } )
km( 'v', '<C-9>', function() require( "util.brackets" ).pad() end, { desc = "括号内加空格" } )

---- 折叠 ---------------------------------------------------------------------------------------
km( 'n', 'zz', 'za', { desc = '开关光标处的折叠（原 za）' } )

---- 补全：唯一的入口，按下即呼出候选并自动填入第一项 --------------------------------------------
---- 菜单已开时再按 = 接受当前选中项（相当于确认）------------------------------------------------
km( "i", "<C-CR>", function()
        local cmp = require( "blink.cmp" )
        if cmp.is_visible() then
                cmp.accept()
        else
                cmp.show_and_insert()
        end
end, { desc = "补全：呼出并填入第一项 / 已打开时确认" } )
