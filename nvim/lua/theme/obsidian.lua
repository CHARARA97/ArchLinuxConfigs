-- Obsidian —— 独立底色主题（UI / 插件 / 诊断）
-- 色源：kitty ~/.config/kitty/themes/minimal-obsidian.conf（石墨底 + 暖白 + #FF0088 强调）
-- 结构仿照 tokyonight 的 groups：调色板 C → 逐组高亮表 H → apply()
-- 语法高亮不在这里：theme/singularity.lua 会在本主题之后叠加（语法组不动）
local M = {}

-- 调色板
-- 主色全部来自 kitty minimal-obsidian；bg_xxx / fg_xxx 是它的层级派生色。
local C = {
        -- 背景层级
        bg               = "#08080A",   -- kitty background
        bg_dark          = "#0E0E0F",
        bg_float         = "#111112",
        bg_popup         = "#141314",
        bg_highlight     = "#181819",
        bg_sidebar       = "#0D0C0E",
        bg_statusline    = "#111112",
        bg_visual        = "#322E39",   -- kitty selection_background
        bg_search        = "#520630",   -- 强调色 #FF0088 压暗

        -- 前景层级
        fg               = "#EEE7DB",   -- kitty foreground
        fg_dark          = "#BBB6AD",
        fg_float         = "#DCD5CA",
        fg_sidebar       = "#C6C8CE",   -- kitty color7
        fg_gutter        = "#545760",   -- kitty inactive_tab_foreground
        border           = "#282B31",   -- kitty inactive_border_color
        border_highlight = "#FF0088",   -- kitty active_border_color
        comment          = "#87837D",
        black            = "#08080A",
        terminal_black   = "#4D5058",   -- kitty color8
        dark3            = "#464442",
        dark5            = "#545760",

        -- 语法色（供独立使用 / 经典组兜底；singularity 会覆盖 @xxx）
        blue             = "#6E9CE3",   -- kitty color4
        blue1            = "#97B8F0",   -- kitty color12
        blue5            = "#80DEE2",   -- kitty color14
        blue7            = "#27344B",
        cyan             = "#5ED4D7",   -- kitty color6
        cyan1            = "#80DEE2",   -- kitty color14
        green            = "#68D878",   -- kitty color2
        green1           = "#8CE39C",   -- kitty color10
        yellow           = "#E3C56E",   -- kitty color3
        yellow1          = "#EED794",   -- kitty color11
        orange           = "#EED794",   -- 无橙色，取亮黄
        red              = "#F0868E",   -- kitty color9
        red1             = "#E5656E",   -- kitty color1
        magenta          = "#FF5CA8",   -- kitty color13
        magenta2         = "#FF0088",   -- kitty color5（强调色）
        purple           = "#FF0088",
        teal             = "#5ED4D7",

        -- 语义
        accent           = "#FF0088",
        error            = "#F0868E",
        warning          = "#E3C56E",
        info             = "#6E9CE3",
        hint             = "#5ED4D7",
        ok               = "#68D878",
        none             = "NONE",

        -- diff / git
        diff = {
                add    = "#152519",
                change = "#151B26",
                delete = "#281A1C",
                text   = "#272F3D",
        },
        git = {
                add    = "#68D878",
                change = "#E3C56E",
                delete = "#F0868E",
        },
}

-- 兼容 tokyonight 的色名（部分组直接引用）
M.colors = C

-- 终端 ANSI 16 色（与 kitty 完全一致）
local TERMINAL = {
        "#1C1D22", "#E5656E", "#68D878", "#E3C56E",
        "#6E9CE3", "#FF0088", "#5ED4D7", "#C6C8CE",
        "#4D5058", "#F0868E", "#8CE39C", "#EED794",
        "#97B8F0", "#FF5CA8", "#80DEE2", "#EBEEF2",
}

-- 高亮表（仿 tokyonight groups/base.lua 逐组定义）
local H = {
        -- ── 编辑器 UI ─────────────────────────────────────────────────────────
        Normal           = { fg = C.fg, bg = C.bg },
        NormalNC         = { fg = C.fg, bg = C.bg },
        NormalSB         = { fg = C.fg_sidebar, bg = C.bg_sidebar },
        NormalFloat      = { fg = C.fg_float, bg = C.bg_float },
        FloatBorder      = { fg = C.border_highlight, bg = C.bg_float },
        FloatTitle       = { fg = C.border_highlight, bg = C.bg_float },
        Cursor           = { fg = C.bg, bg = C.fg },
        lCursor          = { fg = C.bg, bg = C.fg },
        CursorIM         = { fg = C.bg, bg = C.fg },
        CursorLine       = { bg = C.bg_highlight },
        CursorColumn     = { bg = C.bg_highlight },
        ColorColumn      = { bg = C.bg_dark },
        Conceal          = { fg = C.dark5 },
        Directory        = { fg = C.blue },
        EndOfBuffer      = { fg = C.bg },
        ErrorMsg         = { fg = C.error },
        VertSplit        = { fg = C.border },
        WinSeparator     = { fg = C.border, bold = true },
        Folded           = { fg = C.blue, bg = C.bg_highlight },
        FoldColumn       = { bg = C.bg, fg = C.comment },
        SignColumn       = { bg = C.bg, fg = C.fg_gutter },
        SignColumnSB     = { bg = C.bg_sidebar, fg = C.fg_gutter },
        Substitute       = { bg = C.red, fg = C.black },
        LineNr           = { fg = C.fg_gutter },
        CursorLineNr     = { fg = C.orange, bold = true },
        LineNrAbove      = { fg = C.fg_gutter },
        LineNrBelow      = { fg = C.fg_gutter },
        MatchParen       = { fg = C.accent, bold = true },
        ModeMsg          = { fg = C.fg_dark, bold = true },
        MsgArea          = { fg = C.fg_dark },
        MoreMsg          = { fg = C.blue },
        NonText          = { fg = C.dark3 },
        Question         = { fg = C.blue },
        QuickFixLine     = { bg = C.bg_visual, bold = true },
        SpecialKey       = { fg = C.dark3 },
        Whitespace       = { fg = C.fg_gutter },

        -- ── 搜索 / 选区 / 拼写 ───────────────────────────────────────────────
        Search           = { bg = C.bg_search, fg = C.fg },
        IncSearch        = { bg = C.accent, fg = C.black },
        CurSearch        = "IncSearch",
        Visual           = { bg = C.bg_visual },
        VisualNOS        = { bg = C.bg_visual },
        WildMenu         = { bg = C.bg_visual },
        SpellBad         = { sp = C.error, undercurl = true },
        SpellCap         = { sp = C.warning, undercurl = true },
        SpellLocal       = { sp = C.info, undercurl = true },
        SpellRare        = { sp = C.hint, undercurl = true },

        -- ── 弹出菜单 / 状态栏 / 标签页 ────────────────────────────────────────
        Pmenu            = { bg = C.bg_popup, fg = C.fg },
        PmenuMatch       = { bg = C.bg_popup, fg = C.blue1 },
        PmenuSel         = { bg = C.bg_visual, fg = C.fg_float },
        PmenuMatchSel    = { bg = C.bg_visual, fg = C.blue1 },
        PmenuSbar        = { bg = C.bg_dark },
        PmenuThumb       = { bg = C.fg_gutter },
        StatusLine       = { fg = C.fg_sidebar, bg = C.bg_statusline },
        StatusLineNC     = { fg = C.fg_gutter, bg = C.bg_statusline },
        TabLine          = { bg = C.bg, fg = C.dark5 },
        TabLineFill      = { bg = C.bg },
        TabLineSel       = { fg = C.accent, bg = C.bg, bold = true },
        Title            = { fg = C.accent, bold = true },
        WarningMsg       = { fg = C.warning },
        WinBar           = "StatusLine",
        WinBarNC         = "StatusLineNC",

        -- ── 经典语法组兜底（独立使用时有色；会被 singularity 覆盖）───────────
        Bold             = { bold = true, fg = C.fg },
        Italic           = { italic = true, fg = C.fg },
        Underlined       = { underline = true },
        Comment          = { fg = C.comment, italic = true },
        Character        = { fg = C.green },
        Constant         = { fg = C.orange },
        Debug            = { fg = C.orange },
        Delimiter        = "Special",
        Error            = { fg = C.error },
        Function         = { fg = C.blue, bold = true },
        Identifier       = { fg = C.magenta },
        Keyword          = { fg = C.cyan, italic = true },
        Operator         = { fg = C.blue5 },
        PreProc          = { fg = C.cyan },
        Special          = { fg = C.blue1 },
        Statement        = { fg = C.magenta },
        String           = { fg = C.green },
        Todo             = { bg = C.yellow, fg = C.black },
        Type             = { fg = C.blue1 },

        -- ── 其它（仿 base.lua）───────────────────────────────────────────────
        debugBreakpoint  = { bg = "#121720", fg = C.info },
        debugPC          = { bg = C.bg_sidebar },
        dosIniLabel      = "@property",
        helpCommand      = { bg = C.terminal_black, fg = C.blue },
        htmlH1           = { fg = C.magenta, bold = true },
        htmlH2           = { fg = C.blue, bold = true },
        qfFileName       = { fg = C.blue },
        qfLineNr         = { fg = C.dark5 },

        -- ── LSP 基础 ─────────────────────────────────────────────────────────
        LspReferenceText          = { bg = C.bg_highlight },
        LspReferenceRead          = { bg = C.bg_highlight },
        LspReferenceWrite         = { bg = C.bg_highlight },
        LspSignatureActiveParameter = { bg = C.bg_visual, bold = true },
        LspCodeLens               = { fg = C.comment },
        LspInlayHint              = { bg = C.bg_dark, fg = C.dark5 },
        LspInfoBorder             = { fg = C.border_highlight, bg = C.bg_float },
        ComplHint                 = { fg = C.terminal_black },

        -- ── 诊断 ─────────────────────────────────────────────────────────────
        DiagnosticError                 = { fg = C.error },
        DiagnosticWarn                  = { fg = C.warning },
        DiagnosticInfo                  = { fg = C.info },
        DiagnosticHint                  = { fg = C.hint },
        DiagnosticUnnecessary           = { fg = C.terminal_black },
        DiagnosticSignError             = { fg = C.error },
        DiagnosticSignWarn              = { fg = C.warning },
        DiagnosticSignInfo              = { fg = C.info },
        DiagnosticSignHint              = { fg = C.hint },
        DiagnosticFloatingError         = { fg = C.error },
        DiagnosticFloatingWarn          = { fg = C.warning },
        DiagnosticFloatingInfo          = { fg = C.info },
        DiagnosticFloatingHint          = { fg = C.hint },
        DiagnosticVirtualTextError      = { bg = "#24171A", fg = C.error },
        DiagnosticVirtualTextWarn       = { bg = "#221F16", fg = C.warning },
        DiagnosticVirtualTextInfo       = { bg = "#141A24", fg = C.info },
        DiagnosticVirtualTextHint       = { bg = "#122023", fg = C.hint },
        DiagnosticUnderlineError        = { undercurl = true, sp = C.error },
        DiagnosticUnderlineWarn         = { undercurl = true, sp = C.warning },
        DiagnosticUnderlineInfo         = { undercurl = true, sp = C.info },
        DiagnosticUnderlineHint         = { undercurl = true, sp = C.hint },

        -- ── Health ───────────────────────────────────────────────────────────
        healthError      = { fg = C.error },
        healthSuccess    = { fg = C.green1 },
        healthWarning    = { fg = C.warning },

        -- ── Diff / Git ───────────────────────────────────────────────────────
        DiffAdd          = { bg = C.diff.add },
        DiffChange       = { bg = C.diff.change },
        DiffDelete       = { bg = C.diff.delete },
        DiffText         = { bg = C.diff.text },
        diffAdded        = { bg = C.diff.add, fg = C.git.add },
        diffRemoved      = { bg = C.diff.delete, fg = C.git.delete },
        diffChanged      = { bg = C.diff.change, fg = C.git.change },
        diffOldFile      = { fg = C.blue1, bg = C.diff.delete },
        diffNewFile      = { fg = C.blue1, bg = C.diff.add },
        diffFile         = { fg = C.blue },
        diffLine         = { fg = C.comment },
        diffIndexLine    = { fg = C.magenta },
        helpExample      = { fg = C.comment },

        -- ── 插件：blink.cmp（仿 tokyonight groups/blink.lua）─────────────────
        BlinkCmpDoc                 = { fg = C.fg, bg = C.bg_float },
        BlinkCmpDocBorder           = { fg = C.border_highlight, bg = C.bg_float },
        BlinkCmpGhostText           = { fg = C.terminal_black },
        BlinkCmpKindDefault         = { fg = C.fg_dark, bg = C.none },
        BlinkCmpKindCodeium         = { fg = C.teal, bg = C.none },
        BlinkCmpKindCopilot         = { fg = C.teal, bg = C.none },
        BlinkCmpKindSupermaven      = { fg = C.teal, bg = C.none },
        BlinkCmpKindTabNine         = { fg = C.teal, bg = C.none },
        BlinkCmpLabel               = { fg = C.fg, bg = C.none },
        BlinkCmpLabelDeprecated     = { fg = C.fg_gutter, bg = C.none, strikethrough = true },
        BlinkCmpLabelMatch          = { fg = C.blue1, bg = C.none },
        BlinkCmpMenu                = { fg = C.fg, bg = C.bg_float },
        BlinkCmpMenuBorder          = { fg = C.border_highlight, bg = C.bg_float },
        BlinkCmpSignatureHelp       = { fg = C.fg, bg = C.bg_float },
        BlinkCmpSignatureHelpBorder = { fg = C.border_highlight, bg = C.bg_float },

        -- ── 插件：telescope（仿 tokyonight groups/telescope.lua）────────────
        TelescopeBorder         = { fg = C.border_highlight, bg = C.bg_float },
        TelescopeNormal         = { fg = C.fg, bg = C.bg_float },
        TelescopePromptBorder   = { fg = C.accent, bg = C.bg_float },
        TelescopePromptTitle    = { fg = C.accent, bg = C.bg_float },
        TelescopeResultsComment = { fg = C.dark3 },

        -- ── 插件：neo-tree（仿 tokyonight groups/neo-tree.lua）──────────────
        NeoTreeDimText                = { fg = C.fg_gutter },
        NeoTreeFileName               = { fg = C.fg_sidebar },
        NeoTreeGitModified            = { fg = C.orange },
        NeoTreeGitStaged              = { fg = C.green1 },
        NeoTreeGitUntracked           = { fg = C.magenta },
        NeoTreeNormal                 = { fg = C.fg_sidebar, bg = C.bg_sidebar },
        NeoTreeNormalNC               = { fg = C.fg_sidebar, bg = C.bg_sidebar },
        NeoTreeTabActive              = { fg = C.blue, bg = C.bg_dark, bold = true },
        NeoTreeTabInactive            = { fg = C.dark3, bg = C.bg_dark },
        NeoTreeTabSeparatorActive     = { fg = C.blue, bg = C.bg_dark },
        NeoTreeTabSeparatorInactive   = { fg = C.bg, bg = C.bg_dark },

        -- ── 插件：gitsigns（仿 tokyonight groups/gitsigns.lua）──────────────
        GitSignsAdd    = { fg = C.git.add },
        GitSignsChange = { fg = C.git.change },
        GitSignsDelete = { fg = C.git.delete },

        -- ── 插件：notify（仿 tokyonight groups/notify.lua）──────────────────
        NotifyBackground   = { fg = C.fg, bg = C.bg },
        NotifyDEBUGBody    = { fg = C.fg, bg = C.bg },
        NotifyDEBUGBorder  = { fg = "#2E2D2D", bg = C.bg },
        NotifyDEBUGIcon    = { fg = C.comment },
        NotifyDEBUGTitle   = { fg = C.comment },
        NotifyERRORBody    = { fg = C.fg, bg = C.bg },
        NotifyERRORBorder  = { fg = "#4E2E32", bg = C.bg },
        NotifyERRORIcon    = { fg = C.error },
        NotifyERRORTitle   = { fg = C.error },
        NotifyINFOBody     = { fg = C.fg, bg = C.bg },
        NotifyINFOBorder   = { fg = "#27344B", bg = C.bg },
        NotifyINFOIcon     = { fg = C.info },
        NotifyINFOTitle    = { fg = C.info },
        NotifyTRACEBody    = { fg = C.fg, bg = C.bg },
        NotifyTRACEBorder  = { fg = "#520630", bg = C.bg },
        NotifyTRACEIcon    = { fg = C.purple },
        NotifyTRACETitle   = { fg = C.purple },
        NotifyWARNBody     = { fg = C.fg, bg = C.bg },
        NotifyWARNBorder   = { fg = "#4A4128", bg = C.bg },
        NotifyWARNIcon     = { fg = C.warning },
        NotifyWARNTitle    = { fg = C.warning },

        -- ── 插件：aerial（仿 tokyonight groups/aerial.lua）──────────────────
        AerialNormal = { fg = C.fg, bg = C.none },
        AerialGuide  = { fg = C.fg_gutter },
        AerialLine   = "LspInlayHint",

        -- ── 插件：octo（仿 tokyonight groups/octo.lua）──────────────────────
        OctoDetailsLabel          = { fg = C.blue1, bold = true },
        OctoDetailsValue          = "@variable.member",
        OctoDirty                 = { fg = C.orange, bold = true },
        OctoIssueTitle            = { fg = C.purple, bold = true },
        OctoStateChangesRequested = "DiagnosticVirtualTextWarn",
        OctoStateClosed           = "DiagnosticVirtualTextError",
        OctoStateMerged           = { bg = "#21101A", fg = C.magenta },
        OctoStateOpen             = "DiagnosticVirtualTextHint",
        OctoStatePending          = "DiagnosticVirtualTextWarn",
        OctoStatusColumn          = { fg = C.blue1 },

        -- ── 缩进线（blink.indent / indent-blankline）─────────────────────────
        IndentBlanklineChar        = { fg = C.fg_gutter, nocombine = true },
        IndentBlanklineContextChar = { fg = C.blue1, nocombine = true },
        IblIndent                  = { fg = C.fg_gutter, nocombine = true },
        IblScope                   = { fg = C.blue1, nocombine = true },
}

-- LSP / 补全 kind 图标（仿 tokyonight groups/kinds.lua）
local kinds = {
        Array         = "@punctuation.bracket",
        Boolean       = "@boolean",
        Class         = "@type",
        Color         = "Special",
        Constant      = "@constant",
        Constructor   = "@constructor",
        Enum          = "@lsp.type.enum",
        EnumMember    = "@lsp.type.enumMember",
        Event         = "Special",
        Field         = "@variable.member",
        File          = "Normal",
        Folder        = "Directory",
        Function      = "@function",
        Interface     = "@lsp.type.interface",
        Key           = "@variable.member",
        Keyword       = "@lsp.type.keyword",
        Method        = "@function.method",
        Module        = "@module",
        Namespace     = "@module",
        Null          = "@constant.builtin",
        Number        = "@number",
        Object        = "@constant",
        Operator      = "@operator",
        Package       = "@module",
        Property      = "@property",
        Reference     = "@markup.link",
        Snippet       = "Conceal",
        String        = "@string",
        Struct        = "@lsp.type.struct",
        Unit          = "@lsp.type.struct",
        Text          = "@markup",
        TypeParameter = "@lsp.type.typeParameter",
        Variable      = "@variable",
        Value         = "@string",
}
for kind, target in pairs( kinds ) do
        H["LspKind" .. kind]          = { link = target }
        H["BlinkCmpKind" .. kind]     = { link = "LspKind" .. kind }
        H["Aerial" .. kind .. "Icon"] = { link = "LspKind" .. kind }
end

-- 应用：清旧层 → 终端色 → 逐组设置 → 标记主题名
function M.apply()
        -- 与 tokyonight 相同的约定：已有主题时才清空，启动时不碰插件已声明的默认高亮
        if vim.g.colors_name then
                vim.cmd( "hi clear" )
        end
        vim.o.termguicolors = true
        vim.o.background = "dark"

        for i, color in ipairs( TERMINAL ) do
                vim.g["terminal_color_" .. ( i - 1 )] = color
        end

        for name, spec in pairs( H ) do
                if type( spec ) == "string" then spec = { link = spec } end
                vim.api.nvim_set_hl( 0, name, spec )
        end

        vim.g.colors_name = "obsidian"
end

return M
