---- 主题入口 -------------------------------------------------------------------------------------
---- 职责：注册各主题 setup / 切换命令 / 光标高亮 / 默认主题 -------------------------------------
---- 具体配色见同目录 theme/<名字>.lua；两个主题共用的色值见 theme/palette.lua ---------------------

local M = {}

---- 注册各主题的 setup（只注册配色参数，不切换）--------------------------------------------------
require( "theme.tokyonight" )
require( "theme.onedark" )

local singularity = require( "theme.singularity" )

---- 光标颜色 -------------------------------------------------------------------------------------
---- 切主题时 colorscheme / hi clear 会把 Cursor 一起清掉（光标变白），所以每次 ColorScheme 后再套一遍
local function set_cursor()
        vim.api.nvim_set_hl( 0, "Cursor", { fg = "#FF0088", bg = "#FF0088" } )
        vim.api.nvim_command( "highlight Cursor guibg=#FF0088 guifg=#000000" )
end

set_cursor()
vim.g.neovide_cursor_unfocused_outline_width = 0.1
vim.opt.guicursor = "n-v-c-sm:block-Cursor,i-ci-ve:ver25-Cursor,r-cr-o:hor20-Cursor"

---- 插件自带的默认高亮：切换主题时会被 hi clear 擦掉，需要重新声明 -------------------------------
---- 实测：singularity 的底座 tokyonight.load() 会 hi clear，把 blink 在 setup 时用 default=true
---- 定义的 BlinkCmpMenuSelection / BlinkCmpKind 一并清掉 —— 结果是补全菜单的选中项没有高亮。
---- 新增插件高亮时，把模块名加进这张表即可（setup 用 default=true，重复调用安全）。
local PLUGIN_HIGHLIGHTS = { "blink.cmp.highlights" }

local function reapply_plugin_highlights()
        for _, mod in ipairs( PLUGIN_HIGHLIGHTS ) do
                local ok, m = pcall( require, mod )
                if ok and type( m.setup ) == "function" then pcall( m.setup ) end
        end
end

vim.api.nvim_create_autocmd( "ColorScheme", {
        group    = vim.api.nvim_create_augroup( "UserCursorColor", { clear = true } ),
        callback = function()
                set_cursor()
                reapply_plugin_highlights()
        end,
} )

---- 默认主题：Singularity（底座 tokyonight-night）------------------------------------------------
---- 它没有 colors/ 目录，不经过 :colorscheme，所以手动补一次 ColorScheme 事件，让光标颜色 /
---- lualine 等按主题刷新（pattern 用主题名，与 :colorscheme 时一致）-------------------------------
local function use_singularity()
        singularity.apply()
        vim.api.nvim_exec_autocmds( "ColorScheme", { pattern = "singularity" } )
end

use_singularity()

---- 切换命令 -------------------------------------------------------------------------------------
vim.api.nvim_create_user_command( "Toku", function()
        vim.cmd( "colorscheme tokyonight-night" )
        vim.notify( "切换到 TokyoNight night", vim.log.levels.INFO )
end, {} )

vim.api.nvim_create_user_command( "One", function()
        require( "onedark" ).setup( { style = "deep" } )
        vim.cmd( "colorscheme onedark" )
        vim.notify( "切换到 Onedark deep", vim.log.levels.INFO )
end, {} )

vim.api.nvim_create_user_command( "Sing", function()
        use_singularity()
        vim.notify( "切换到 Singularity（语法白色 / 注释 字符串 宏 数字 保留彩色）", vim.log.levels.INFO )
end, {} )

vim.api.nvim_create_user_command( "Theme", function()
        vim.notify( "当前主题: " .. ( vim.g.colors_name or "unknown" ), vim.log.levels.INFO )
end, {} )

return M
