-- pretty_hover：把 LSP hover 内容重排成更易读的结构。
-- 它自己发 textDocument/hover 请求并渲染窗口，所以要在键位里调 .hover()，
-- 而不是覆盖 vim.lsp.buf.hover（K 的绑定见 lsp/init.lua）。
-- 内置识别 doxygen 标签：@brief @param @tparam @return @retval @see @note @warning @error。

local pretty_hover = require( "pretty_hover" )
local C = require( "theme.obsidian" ).colors
pretty_hover.setup( {
        -- 窗口
        border     = "rounded",
        wrap       = true,
        max_width  = nil,     -- nil = 按内容自适应
        max_height = nil,
        toggle     = false,   -- true = 窗口可聚焦（光标能进去滚动），false = 纯展示
        -- 多 LSP 合并（同一 buffer 挂多个 server 时）
        multi_server = true,
        -- 结构识别：默认值已覆盖 doxygen 常用标签，这里补充一些 C/C++ 常见的
        -- - @brief / @details → 加粗整行
        line = {
                detect = { "[\\@]brief", "[\\@]details" },
                styler = "**",
        },
        -- - @param 等成组显示
        group = {
                detect = {
                        ["Parameters"] = { "[\\@]param", "[\\@]*param*", "[\\@]param[%[%]]" },
                        ["Types"]      = { "[\\@]tparam" },
                        ["Exception"]  = { "[\\@]throws", "[\\@]exception" },
                        ["See"]        = { "[\\@]see", "[\\@]sa" },
                        ["Return Value"] = { "[\\@]retval", "[\\@]returns" },
                },
                styler = "`",
        },
        -- - @return → 加粗
        return_statement = { "[\\@]return", "[\\@]*return*", "[\\@]returns" },
        -- 高亮：警告/错误/提示三类，颜色取自 Obsidian 调色板
        hl = {
                error = {
                        color  = C.error,
                        detect = { "[\\@]error", "[\\@]bug", "[\\@]warning" },
                        line   = false,
                },
                warning = {
                        color  = C.warning,
                        detect = { "[\\@]thread_safety", "[\\@]throw", "[\\@]attention", "[\\@]important" },
                        line   = false,
                },
                info = {
                        color  = C.info,
                        detect = { "[\\@]remark", "[\\@]note", "[\\@]notes", "[\\@]todo" },
                },
        },
} )
