-- blink.indent：只要静态缩进竖线。
-- 关掉了它自带的其他能力：scope（当前层级高亮，随光标变）、mappings（ii/ai textobject 与 [i ]i 跳转）。
-- 线条颜色由主题的 BlinkIndent 组提供，插件不给默认色（不配就看不见）。

local indent = require( "blink.indent" )
indent.setup( {
        static = {
                enabled  = true,
                char     = "│",   -- 细线；插件默认是 ▎（粗条）
                priority = 1,

                -- 按缩进层数取色：插件用 highlights[level % #highlights + 1]，数组长度即循环周期。
                -- level 从 0 开始（顶格 = 0），对应关系：[1] 顶格、[2] 第 1 级、[3] 第 2 级……
                -- 当前：顶格到第 4 级浅色，第 5 级起深色，13 级之后循环回浅色。
                -- 注意层级 = 缩进空格数 / shiftwidth（全局 8，见 config/options.lua）。
                highlights = {
                        "BlinkIndent",     -- [1]  顶格
                        "BlinkIndent",     -- [2]  第 1 级
                        "BlinkIndent",     -- [3]  第 2 级
                        "BlinkIndent",     -- [4]  第 3 级
                        "BlinkIndent",     -- [5]  第 4 级
                        "BlinkIndentDeep", -- [6]  第 5 级起用深色
                        "BlinkIndentDeep", -- [7]  第 6 级
                        "BlinkIndentDeep", -- [8]  第 7 级
                        "BlinkIndentDeep", -- [9]  第 8 级
                        "BlinkIndentDeep", -- [10] 第 9 级
                        "BlinkIndentDeep", -- [11] 第 10 级
                        "BlinkIndentDeep", -- [12] 第 11 级
                        "BlinkIndentDeep", -- [13] 第 12 级
                },
        },

        scope = { enabled = false },

        -- textobject / motion 全关（留空字符串即禁用）
        mappings = {
                object_scope             = "",
                object_scope_with_border = "",
                goto_top                 = "",
                goto_bottom              = "",
        },

        -- 不画线的地方，沿用插件默认，写出来方便改
        blocked = {
                buftypes  = { include_defaults = true },   -- terminal / quickfix / nofile / prompt
                filetypes = { include_defaults = true },   -- lspinfo / help / man / gitcommit / dashboard 等
        },
} )
