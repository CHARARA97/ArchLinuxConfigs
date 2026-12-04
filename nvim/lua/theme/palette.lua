---- 调色板：tokyonight 与 singularity 共用的色值 -------------------------------------------------
---- 改这里，两个主题一起变；各主题独有的色值留在 theme/<名字>.lua 的 diff 表里 -----------------

local M = {}

---- 给颜色叠样式 ---------------------------------------------------------------------------------
function M.S( color, style )
        return vim.tbl_extend( "force", { fg = color }, style or {} )
end

---- 给颜色加下划线 -------------------------------------------------------------------------------
function M.U( color )
        return { fg = color, underline = true }
end

---- 共用色值 -------------------------------------------------------------------------------------
M.shared = {
        fg              = "#C0CAF5",

        ---- 注释 -------------------------------------------------------------------------------
        comment         = "#8BCD5B",
        comment_error   = "#F7768E",
        comment_warn    = "#E0AF68",
        comment_todo    = "#7AA2F7",
        comment_note    = "#1ABC9C",
        comment_info    = "#0DB9D7",
        comment_hint    = "#1ABC9C",

        ---- 字符串 / 字符 -----------------------------------------------------------------------
        string          = "#6A9955",
        string_doc      = "#E0AF68",
        string_regex    = "#B4F9F8",
        -- string_escape   = "#BB9AF7",
        string_escape   = "#EFBD5D",
        string_special  = "#2AC3DE",

        ---- UI 元素 -----------------------------------------------------------------------------
        indent_line      = "#3B4261",   -- 缩进竖线：比背景亮一点点，不抢眼
        indent_line_deep = "#F7768E",  -- 深层缩进的线：更亮，提示嵌套过深

        ---- 数字 / 宏 / 关键字 ------------------------------------------------------------------
        number          = "#FF9E64",
        macro           = "#7DCFFF",
        keyword         = "#9D7CD8",
        keyword_fn      = "#BB9AF7",
}

return M
