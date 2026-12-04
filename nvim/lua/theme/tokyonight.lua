---- TokyoNight night ------------------------------------------------------------------------------
local P = require( "theme.palette" )

require( 'tokyonight' ).setup(
        {
                style           = "night",
                transparent     = false,
                terminal_colors = true,
                cache           = false,
                styles =
                {
                        comments  = { italic = true, bold = true },
                        keywords  = { italic = true },
                        functions = { italic = true, bold = true },
                },
                on_highlights = function( hl, c )

                        ---- 调色板 ------------------------------------------------------------
                        ---- 共用色值见 theme/palette.lua，这里只列 tokyonight 独有的 ------------------
                        local C = vim.tbl_extend( "force", P.shared, {
                                keyword_import    = "#7DCFFF",
                                keyword_storage   = "#2AC3DE",
                                keyword_directive = "#7DCFFF",
                                keyword_modifier  = "#27A1B9",

                                boolean           = "#FF9E64",

                                function_def      = "#7AA2F7",
                                function_call     = "#7AA2F7",
                                function_builtin  = "#2AC3DE",
                                function_macro    = "#7DCFFF",
                                constructor       = "#BB9AF7",

                                type              = "#2AC3DE",
                                type_builtin      = "#27A1B9",

                                variable          = "#C0CAF5",
                                variable_builtin  = "#F65866",
                                variable_member   = "#73DACA",
                                variable_param    = "#EFBD5D",

                                constant          = "#FF9E64",

                                property          = "#73DACA",

                                operator          = "#89DDFF",
                                punctuation_bracket = "#A9B1D6",
                                punctuation_delim = "#FFFFFF",

                                tag               = "#BB9AF7",
                                tag_attr          = "#73DACA",
                                tag_delim         = "#2AC3DE",

                                label             = "#7AA2F7",
                                attribute         = "#7DCFFF",
                                decorator         = "#7DCFFF",

                                diff_add          = "#449DAB",
                                diff_del          = "#914C54",
                                diff_change       = "#6183BB",
                        } )

                        local bold   = { bold = true }
                        local italic = { italic = true }
                        local bi = { bold = true, italic = true }

                        local S, U = P.S, P.U

                        ---- 注释(Comment) — Treesitter --------------------------------------------
                        hl["@comment"]                = S( C.comment, italic )
                        hl["@comment.documentation"]  = S( C.comment, italic )
                        hl["@comment.error"]          = S( C.comment_error, italic )
                        hl["@comment.warning"]        = S( C.comment_warn,  italic )
                        hl["@comment.todo"]           = S( C.comment_todo,  bi )
                        hl["@comment.note"]           = S( C.comment_note,  italic )
                        hl["@comment.info"]           = S( C.comment_info,  italic )
                        hl["@comment.hint"]           = S( C.comment_hint,  italic )

                        ---- Doxygen(C/C++ 文档注释) — 语言专属高亮组(@xxx.doxygen) ----------------
                        ---- 来源：nvim-treesitter 的 c/cpp injections.scm 把 /** */ /// //! 注入给
                        ---- doxygen parser；语言专属组只在 doxygen 里生效，不影响代码里的同名通用组
                        ---- 标签名：@brief/@param/@return/@note/@warning/@todo/@code ... ----------
                        hl["@keyword.doxygen"]               = S( C.keyword_import, italic )
                        hl["@keyword.modifier.doxygen"]      = S( C.keyword_modifier, italic )
                        ---- @param 后面的参数名 --------------------------------------------------
                        hl["@variable.parameter.doxygen"]    = S( C.variable_param, italic )
                        hl["@variable.doxygen"]              = S( C.variable, italic )
                        ---- 链接/函数引用、@code{.cpp} 的代码块语言 --------------------------------
                        hl["@function.doxygen"]              = S( C.function_call, italic )
                        hl["@label.doxygen"]                 = S( C.type, italic )
                        ---- \a \c 之类转义命令 ----------------------------------------------------
                        hl["@tag.doxygen"]                   = S( C.tag, italic )
                        ---- 行内强调(\a word，行首写才稳定生效) ----------------------------------
                        hl["@markup.italic.doxygen"]         = S( C.string_doc, italic )
                        ---- 注释内标点/运算符压成注释色 -------------------------------------------
                        hl["@punctuation.delimiter.doxygen"] = S( C.comment, italic )
                        hl["@punctuation.bracket.doxygen"]   = S( C.comment, italic )
                        hl["@operator.doxygen"]              = S( C.comment, italic )

                        ---- 关键字(Keyword) — Treesitter ------------------------------------------
                        hl["@keyword"]                = S( C.keyword, bold )
                        hl["@keyword.function"]       = S( C.keyword_fn )
                        hl["@keyword.return"]         = S( C.keyword, bold )
                        hl["@keyword.conditional"]    = S( C.keyword_fn )
                        hl["@keyword.repeat"]         = S( C.keyword_fn )
                        hl["@keyword.exception"]      = S( C.keyword_fn )
                        hl["@keyword.import"]         = S( C.keyword_import, italic )
                        hl["@keyword.storage"]        = S( C.keyword_storage )
                        hl["@keyword.directive"]      = S( C.keyword_directive )
                        hl["@keyword.operator"]       = S( C.operator )
                        hl["@keyword.coroutine"]      = S( C.keyword, bold )
                        hl["@keyword.modifier"]       = S( C.keyword_modifier, bold )
                        hl["@keyword.type"]           = S( C.keyword_import )

                        ---- 字符串(String) — Treesitter -------------------------------------------
                        hl["@string"]                 = S( C.string )
                        hl["@string.documentation"]   = S( C.string_doc )
                        hl["@string.regex"]           = S( C.string_regex )
                        hl["@string.escape"]          = S( C.string_escape )
                        hl["@string.special"]         = S( C.string_special )
                        hl["@string.special.symbol"]  = S( C.string_special )
                        hl["@string.special.url"]     = U( C.keyword_import )

                        ---- 字符 / 数字 / 布尔 — Treesitter ---------------------------------------
                        hl["@character"]              = S( C.string )
                        hl["@character.special"]      = S( C.string_special )
                        hl["@number"]                 = S( C.number )
                        hl["@number.float"]           = S( C.number )
                        hl["@boolean"]                = S( C.boolean )

                        ---- 函数 / 方法 — Treesitter ----------------------------------------------
                        hl["@function"]               = S( C.function_def, bold )
                        hl["@function.call"]          = S( C.function_call )
                        hl["@function.builtin"]       = S( C.function_builtin )
                        hl["@function.macro"]         = S( C.function_macro )
                        hl["@method"]                 = S( C.function_def, bold )
                        hl["@method.call"]            = S( C.function_call )
                        hl["@constructor"]            = S( C.constructor )

                        ---- 类型 — Treesitter -----------------------------------------------------
                        hl["@type"]                   = S( C.type )
                        hl["@type.builtin"]           = S( C.type_builtin )
                        hl["@type.definition"]        = S( C.type )
                        hl["@type.qualifier"]         = S( C.keyword )

                        ---- 变量 — Treesitter -----------------------------------------------------
                        hl["@variable"]               = S( C.variable )
                        hl["@variable.builtin"]       = S( C.variable_builtin )
                        hl["@variable.member"]        = S( C.variable_member )
                        hl["@variable.parameter"]     = S( C.variable_param )
                        hl["@variable.parameter.builtin"] = S( "#DAB484" )

                        ---- 常量 / 属性 / 枚举 / 模块 — Treesitter --------------------------------
                        hl["@constant"]               = S( C.constant )
                        hl["@constant.builtin"]       = S( C.function_builtin )
                        hl["@constant.macro"]         = S( C.function_macro )
                        hl["@property"]               = S( C.property )
                        hl["@enum"]                   = S( C.type )
                        hl["@enum.member"]            = S( C.keyword_fn )
                        hl["@namespace"]              = S( C.keyword_import )
                        hl["@namespace.builtin"]      = S( C.variable_builtin )
                        hl["@module"]                 = S( C.keyword_import )
                        hl["@module.builtin"]         = S( C.function_builtin )

                        ---- 预处理器 / 宏 — Treesitter --------------------------------------------
                        hl["@preproc"]                = S( C.keyword_import )
                        hl["@macro"]                  = S( C.keyword_import )
                        hl["@define"]                 = S( C.keyword_import )
                        hl["@include"]                = S( C.keyword_import )

                        ---- HTML/XML 标签 — Treesitter --------------------------------------------
                        hl["@tag"]                    = S( C.tag )
                        hl["@tag.attribute"]          = S( C.tag_attr )
                        hl["@tag.delimiter"]          = S( C.tag_delim )

                        ---- 运算符 / 标点 — Treesitter --------------------------------------------
                        hl["@operator"]               = S( C.operator )

                        ---- 运算符细分 — 默认与 @operator 同色 ----------------------------------
                        hl["@operator.arithmetic"]    = S( C.operator )
                        hl["@operator.comparison"]    = S( C.operator )
                        hl["@operator.logical"]       = S( C.operator )
                        hl["@operator.bitwise"]       = S( C.operator )
                        hl["@operator.assignment"]    = S( C.operator )
                        hl["@operator.unary"]         = S( C.operator )
                        hl["@operator.member"]        = S( C.operator )
                        hl["@operator.update"]        = S( C.operator )

                        ---- 关键字运算符 / 标点类（沿用各自原始色）---------------------------
                        hl["@operator.sizeof"]        = S( C.operator )
                        hl["@operator.alloc"]         = S( C.operator )
                        hl["@operator.ternary"]       = S( C.operator )
                        hl["@operator.scope"]         = S( C.punctuation_delim )
                        hl["@operator.dot"]           = S( C.punctuation_delim )
                        hl["@operator.init"]          = S( C.punctuation_delim )
                        hl["@operator.destructor"]    = S( C.punctuation_delim )
                        hl["@operator.subscript"]     = S( C.punctuation_bracket )
                        hl["@operator.declarator"]    = S( C.operator )
                        hl["@punctuation.delimiter"]  = S( C.punctuation_delim )
                        hl["@punctuation.bracket"]    = S( C.punctuation_bracket )
                        hl["@punctuation.special"]    = S( C.punctuation_delim )
                        hl["@label"]                  = S( C.label )

                        ---- 缩进竖线（blink.indent）------------------------------------------
                        hl["BlinkIndent"]             = S( C.indent_line )
                        hl["BlinkIndentDeep"]         = S( C.indent_line_deep )
                        hl["@attribute"]              = S( C.attribute )
                        hl["@decorator"]              = S( C.decorator )

                        ---- Diff — Treesitter -----------------------------------------------------
                        hl["@diff.plus"]              = S( C.diff_add )
                        hl["@diff.minus"]             = S( C.diff_del )
                        hl["@diff.delta"]             = S( C.diff_change )

                        ---- LSP Semantic Tokens → 链接到 Treesitter 组 ----------------------------
                        hl["@lsp.type.comment"]        = "@comment"
                        hl["@lsp.type.keyword"]        = "@keyword"
                        hl["@lsp.type.string"]         = "@string"
                        hl["@lsp.type.number"]         = "@number"
                        hl["@lsp.type.boolean"]        = "@boolean"
                        hl["@lsp.type.function"]       = "@function"
                        hl["@lsp.type.method"]         = "@method"
                        hl["@lsp.type.type"]           = "@type"
                        hl["@lsp.type.class"]          = "@type"
                        hl["@lsp.type.struct"]         = "@type"
                        hl["@lsp.type.enum"]           = "@type"
                        hl["@lsp.type.interface"]      = "@type"
                        hl["@lsp.type.typeParameter"]  = "@type"
                        hl["@lsp.type.variable"]       = "@variable"
                        hl["@lsp.type.parameter"]      = "@variable.parameter"
                        hl["@lsp.type.property"]       = "@property"
                        hl["@lsp.type.enumMember"]     = "@variable"
                        hl["@lsp.type.namespace"]      = "@namespace"
                        hl["@lsp.type.macro"]          = "@function.macro"
                        hl["@lsp.type.decorator"]      = "@attribute"
                        hl["@lsp.type.operator"]       = "@operator"
                        hl["@lsp.type.modifier"]       = "@keyword"
                        hl["@lsp.type.regexp"]         = "@string.regex"

                        ---- 当前行号 --------------------------------------------------------------
                        hl.CursorLineNr = { fg = "#FF9E64", bold = true }
                end,
        }
)
