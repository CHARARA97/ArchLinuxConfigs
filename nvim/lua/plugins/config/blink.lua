---- blink.cmp：补全前端 -------------------------------------------------------------------------
---- 使用约定（本配置的核心诉求）：
----   1. 正常打字**绝不**触发补全——打什么就是什么
----   2. 只有主动按 <C-CR> 才拉出菜单，并且立即把第一项填进缓冲区
----   3. 其余键位用 blink 默认 preset
---- 所以下面的 completion.trigger 把「所有自动弹出」逐个关掉，menu.auto_show 再兜一层底。

local ok, blink = pcall( require, "blink.cmp" )
if not ok then
        vim.notify( "[plugins] blink.cmp 未安装，运行 :Syu 下载", vim.log.levels.WARN )
        return
end

blink.setup( {
        ---- 只保留 preset：它的绑定（<Tab>/<S-Tab>/<C-n>/<C-p>/<C-y>/<C-e>/<spc> …）全部
        ---- 只在补全菜单打开时才生效，并带 fallback，不会影响正常输入 ---------------------------
        ---- 补全入口键 <C-CR> 不在这里配：实测 blink 会解析但不实际绑定（只绑了 <Tab>/<S-Tab>），
        ---- 所以改由 lua/config/keymaps/edit.lua 显式绑定到 blink 的 API -------------------------
        ---- 显式摘掉 <C-space>：它是你的输入法切换键 -------------------------------------------
        ---- blink preset 里 <C-space> = { show, show_documentation, hide_documentation }，且**没有
        ---- fallback** —— 不摘掉的话，按 Ctrl+Space 切输入法的同时还会弹出补全菜单。
        ---- preset 里其余键（<Tab>/<C-n>/<C-p>/<C-y>/<C-e>/<C-b>/<C-f>/<C-k>/<Up>/<Down>）都带
        ---- fallback，菜单没开时原样透传给 Vim 内置行为，不影响正常输入。
        keymap = {
                preset = "default",
                ["<C-space>"] = false,
        },

        ---- 模糊匹配引擎 ---------------------------------------------------------------------
        ---- 默认 prefer_rust_with_warning 会在预编译库缺失时【每次启动弹警告并卡住等 ENTER】。
        ---- 改成 prefer_rust：有 Rust 库就用，没有就静默回退 Lua，不打扰。
        ---- （已在本机 `cargo build --release` 编译好，见 README 的说明）
        fuzzy = { implementation = "prefer_rust" },

        completion = {
                ---- 关掉一切「自动」：正常打字、退格、输入触发字符、接受后继续输入，都不弹菜单 ------
                trigger = {
                        show_on_keyword                       = false,
                        show_on_trigger_character             = false,
                        show_on_insert_on_trigger_character   = false,
                        show_on_accept_on_trigger_character   = false,
                        show_on_insert                        = false,
                        show_on_backspace                     = false,
                        show_on_backspace_in_keyword          = false,
                        show_on_backspace_after_accept        = false,
                        show_on_backspace_after_insert_enter  = false,
                },

                ---- 双保险：即使上面的 trigger 全被绕过，菜单也不自动出现 ----------------------
                menu = { auto_show = false },

                ---- 选中即插入：这样 <C-CR> 一按，结果就直接落进缓冲区 --------------------------
                list = { selection = { preselect = true, auto_insert = true } },

                ---- 不自动弹文档窗，想看时按 <C-space>（preset 的 show_documentation）-----------
                documentation = { auto_show = false },

                ---- 不显示行内 ghost text（那就成了"看着像打进去但其实没打进去"）----------------
                ghost_text = { enabled = false },
        },
} )
