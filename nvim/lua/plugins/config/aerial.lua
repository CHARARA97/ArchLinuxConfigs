---- aerial.nvim：代码大纲 ------------------------------------------------------------------------
---- 自定义项（其余保持默认）：
----   right        → layout.default_direction = "right"（永远开在右边）
----   变量/常量     → filter_kind 补 Constant / Variable / Field / Property
----   C++ 更准      → backends 改为 lsp 优先（clangd 能处理宏与模板，treesitter 只做语法）
----   视觉辅助      → 树线、悬停高亮、整行高亮、跳转闪烁
----   <space>       → jump
----   l             → tree_toggle（切换当前节点的展开状态）
----
---- 关于「默认折叠到上一级」：做了但没法干净实现，原因是 aerial 的树折叠依赖 fold 机制，
---- 而本配置全局设了 foldmethod="marker" / foldlevel=99（见 lua/config/options.lua），
---- set_collapse_level 只会设置窗口的 foldlevel，会被全局值顶回去；而开启 link_tree_to_folds
---- 又会反过来改源码窗口的 foldlevel（打开大纲就折叠代码），副作用不可接受。
---- 因此改为手动：打开大纲后按 zm 收起一层、zM 全收、zr/zR 展开（都是 aerial 默认键位）。

require( "aerial" ).setup( {
        ---- 数据源：LSP 优先 ---------------------------------------------------------------
        backends = { "lsp", "treesitter", "markdown", "asciidoc", "man" },

        ---- 布局：永远右侧 ----------------------------------------------------------------
        layout = {
                default_direction = "right",
        },

        ---- 显示哪些符号 ----------------------------------------------------------------
        ---- Constant：顶层 const；Variable：局部变量；
        ---- Field / Property：C++ 类的成员变量（clangd 标成 Field，漏了就不显示成员）
        filter_kind = {
                "Class", "Constructor", "Enum", "Function", "Interface",
                "Module", "Method", "Struct", "Field", "Property",
                "Constant", "Variable",
        },

        ---- 视觉辅助 ----------------------------------------------------------------------
        show_guides         = true,             -- 缩进树线
        highlight_closest   = true,             -- 高亮光标所在符号
        highlight_on_hover  = true,             -- 鼠标悬停高亮
        highlight_mode      = "full_width",     -- 高亮整行（默认只高亮符号名）
        highlight_on_jump   = 300,              -- 跳转后闪烁 300ms

        ---- 键位（深度合并，只覆盖这两项）-------------------------------------------------
        keymaps = {
                ["<space>"] = "actions.jump",
                ["l"]       = "actions.tree_toggle",
        },
} )
