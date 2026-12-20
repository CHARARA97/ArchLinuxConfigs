-- 主题入口
-- 架构：
-- 1. obsidian 当**底色主题**：背景 / UI / 浮窗 / 插件集成色由 theme/obsidian.lua 独立定义
-- 2. singularity 当**语法层**：只覆盖 @xxx / 传统语法组，不动 UI
-- 3. 叠加顺序：底色 → 光标 → 插件高亮 → 语法层
-- 命令：:Obsidian 重新应用整套主题；:Sing 只重新叠加语法层；:Theme 查看当前状态

local M = {}

-- 注册 Obsidian 的界面高亮，语法层保持不动
local obsidian = require( "theme.obsidian" )
local singularity = require( "theme.singularity" )

-- 光标颜色
-- colorscheme / hi clear 会把 Cursor 一起清掉（光标变白），所以每次 ColorScheme 后再套一遍
local function set_cursor()
        vim.api.nvim_set_hl( 0, "Cursor", { fg = "#FF0088", bg = "#FF0088" } )
        vim.api.nvim_command( "highlight Cursor guibg=#FF0088 guifg=#000000" )
end

set_cursor()
vim.g.neovide_cursor_unfocused_outline_width = 0.1
vim.opt.guicursor = "n-v-c-sm:block-Cursor,i-ci-ve:ver25-Cursor,r-cr-o:hor20-Cursor"

-- 插件自带的默认高亮：切换主题 / hi clear 时会被擦掉，需要重新声明
-- 新增插件若发现高亮缺失，把它的 xxx.highlights 模块加进这张表（setup 用 default=true，可重复调用）
local PLUGIN_HIGHLIGHTS = { "blink.cmp.highlights" }

local function reapply_plugin_highlights()
        for _, mod in ipairs( PLUGIN_HIGHLIGHTS ) do
                local ok, m = pcall( require, mod )
                if ok and type( m.setup ) == "function" then pcall( m.setup ) end
        end
end

-- 应用整套主题：Obsidian 底色 → 光标 → 插件高亮 → Singularity 语法层
local function apply_theme()
        obsidian.apply()
        set_cursor()
        reapply_plugin_highlights()
        singularity.apply_syntax()
end

-- 【核心】ColorScheme 之后：光标 → 插件高亮 → 语法层
-- 这个自动命令必须在任何 :colorscheme 之前注册
vim.api.nvim_create_autocmd( "ColorScheme", {
        group    = vim.api.nvim_create_augroup( "UserThemeLayer", { clear = true } ),
        callback = function()
                set_cursor()
                reapply_plugin_highlights()
                singularity.apply_syntax()
        end,
} )

-- 启动：先铺 Obsidian 底色，再叠语法层（自动命令此时尚未因 colorscheme 触发）
apply_theme()

-- 命令
vim.api.nvim_create_user_command( "Obsidian", function()
        apply_theme()
        vim.notify( "已应用 Obsidian 主题", vim.log.levels.INFO )
end, {} )

vim.api.nvim_create_user_command( "Sing", function()
        singularity.apply_syntax()
        vim.notify( "已重新叠加 Singularity 语法层", vim.log.levels.INFO )
end, {} )

vim.api.nvim_create_user_command( "Theme", function()
        vim.notify( "底色: " .. ( vim.g.colors_name or "unknown" ) .. "   语法层: singularity", vim.log.levels.INFO )
end, {} )

return M
