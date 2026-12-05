-- TokyoNight night —— 只负责「界面底色」
-- 职责：背景 / 状态栏 / 浮窗 / 补全菜单 / 插件集成色，都由 tokyonight 自带配色提供
-- 语法高亮不在这里：theme/singularity.lua 会在主题加载后覆盖所有 @xxx 语法组
-- （所以这里不要再写 hl["@xxx"]，写了也会被覆盖，属于死代码）

require( 'tokyonight' ).setup(
        {
                style           = "night",
                transparent     = false,
                terminal_colors = true,
                cache           = false,

                -- 这里只保留 tokyonight 没提供、但界面需要的几个组
                on_highlights = function( hl )
                        -- 缩进竖线（blink.indent 不提供默认色，必须由主题给）
                        -- 色值与 theme/singularity.lua 的 C.indent_line 保持一致
                        hl["BlinkIndent"]     = { fg = "#3B4261" }
                        hl["BlinkIndentDeep"] = { fg = "#F7768E" }

                        -- 当前行号：比普通行号亮，提示光标位置
                        hl.CursorLineNr = { fg = "#FF9E64", bold = true }
                end,
        }
)
