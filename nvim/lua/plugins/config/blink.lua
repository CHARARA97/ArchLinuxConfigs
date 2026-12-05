-- blink.cmp：补全。核心约定是「正常打字绝不弹菜单，只有主动按 <C-CR> 才拉出」。
-- 所以下面关掉所有自动触发。<C-CR> 的绑定不在这里：blink 会解析这个键但不实际绑定，
-- 改由 config/keymaps/edit.lua 显式调到 blink 的 API。

local blink = require( "blink.cmp" )
blink.setup( {
        -- <C-space> 必须摘掉：它是输入法切换键，而 preset 里这一项没有 fallback，
        -- 不摘的话切输入法会顺带弹出补全菜单。其余 preset 键都带 fallback，菜单没开时透传。
        keymap = {
                preset = "default",
                ["<C-space>"] = false,
        },

        -- 默认的 prefer_rust_with_warning 在 Rust 库缺失时会每次启动弹警告并等 ENTER。
        -- prefer_rust：有库就用，没有静默回退 Lua。
        fuzzy = { implementation = "prefer_rust" },

        completion = {
                -- 关掉一切自动弹出：打字、退格、触发字符、接受后继续输入
                trigger = {
                        show_on_keyword                      = false,
                        show_on_trigger_character            = false,
                        show_on_insert_on_trigger_character  = false,
                        show_on_accept_on_trigger_character  = false,
                        show_on_insert                       = false,
                        show_on_backspace                    = false,
                        show_on_backspace_in_keyword         = false,
                        show_on_backspace_after_accept       = false,
                        show_on_backspace_after_insert_enter = false,
                },
                menu          = { auto_show = false },   -- 双保险
                list          = { selection = { preselect = true, auto_insert = true } },  -- 选中即插入
                documentation = { auto_show = false },   -- 文档窗手动开
                ghost_text    = { enabled = false },     -- 不要行内假文字
        },
} )
