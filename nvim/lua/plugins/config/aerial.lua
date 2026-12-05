-- aerial：代码大纲，永远开在右侧。
-- 与默认不同的地方：
--   backends    lsp 优先（clangd 能处理宏和模板，treesitter 只做语法）
--   filter_kind 补 Field / Property —— clangd 把 C++ 成员变量标成 Field，
--               漏了这项成员变量就不显示；另外补 Constant / Variable
--   视觉        树线、悬停高亮、整行高亮、跳转闪烁
--   键位        <space> 跳转，l 切换展开
--
-- 关于默认折叠：没做成。aerial 的树折叠依赖 fold 机制，而全局是
-- foldmethod=marker / foldlevel=99（见 config/options.lua），set_collapse_level 设的
-- 窗口 foldlevel 会被顶回去；开 link_tree_to_folds 又会连带折叠源码窗口，副作用不可接受。
-- 改用 aerial 自带键位手动折叠：zm 收一层 / zM 全收 / zr / zR 展开。

require( "aerial" ).setup( {
        backends = { "lsp", "treesitter", "markdown", "asciidoc", "man" },

        layout = { default_direction = "right" },

        filter_kind = {
                "Class", "Constructor", "Enum", "Function", "Interface",
                "Module", "Method", "Struct", "Field", "Property",
                "Constant", "Variable",
        },

        show_guides        = true,             -- 缩进树线
        highlight_closest  = true,             -- 高亮光标所在符号
        highlight_on_hover = true,             -- 鼠标悬停高亮
        highlight_mode     = "full_width",     -- 高亮整行（默认只高亮符号名）
        highlight_on_jump  = 300,              -- 跳转后闪烁 300ms

        keymaps = {
                ["<space>"] = "actions.jump",
                ["l"]       = "actions.tree_toggle",
        },
} )
