-- Singularity —— 只负责语法高亮
-- 背景 / UI / 插件集成色由 tokyonight-night 提供，本文件只覆盖语法组。
-- 高亮优先级（vim.hl.priorities）：
-- VIM syntax 50  <  TS treesitter 100  <  LSP semantic_tokens 125
-- 各块「捕获清单」里的 TS / LSP / VIM 就指这三层。同一位置 LSP 会盖住 TS。
-- 改色：改调色板 C 里的色值。
-- 改某个语义：改该块里的 local 变量，一处影响该块所有相关组。
-- 加新语义：参照相邻块的结构，捕获清单 + 共享变量 + 单独设置的例外项。
local M = {}

-- 底座：背景 / UI / 插件集成色都来自 tokyonight-night
M.base = { plugin = "tokyonight.nvim", style = "night", colors_name = "tokyonight-night" }

-- 调色板
-- 全部色值集中在这一张表里，没有任何外部依赖

local C = {
        -- 主体色：全白主题靠它
        white            = "#C0CAF5",
        grey             = "#666666",

        -- 运算符
        operator         = "#EFBD5D",

        -- 函数定义
        function_def     = "#7AA2F7",

        -- 内存
        alloc            = "#F65866",

        -- 构造函数 / 成员函数名
        constructor      = "#BB9AF7",

        -- doxygen 注释内标签
        doxygen_function = "#7AA2F7",
        doxygen_variable = "#C0CAF5",
        -- doxygen_param    = "#EFBD5D",
        doxygen_param    = "#C0CAF5",
        doxygen_tag      = "#BB9AF7",

        -- vimdoc 标题分隔线要靠背景色盖住，不能刷白
        vimdoc_hidden    = "#1A1B26",

        -- 以下原属 theme/palette.lua，现已并入
        -- 注释 / 字符串 / 数字
        -- comment          = "#8BCD5B",
        comment          = "#0DB9D7",
        comment_error    = "#F7768E",
        comment_warn     = "#E0AF68",
        comment_todo     = "#7AA2F7",
        comment_note     = "#1ABC9C",

        -- 字符串 / 字符
        -- string           = "#6A9955",
        string           = "#8BCD5B",
        string_doc       = "#E0AF68",
        string_regex     = "#B4F9F8",
        string_escape    = "#EFBD5D",
        string_special   = "#2AC3DE",

        -- UI
        indent_line      = "#3B4261",   -- 缩进竖线
        indent_line_deep = "#F7768E",   -- 深层缩进

        -- 数字 / 宏 / 关键字
        number           = "#FF9E64",
        macro            = "#7DCFFF",
        keyword          = "#9D7CD8",
        keyword_fn       = "#BB9AF7",
}

-- 局部样式
local bold   = { bold = true }
local italic = { italic = true }
local bi     = { bold = true, italic = true }
local under  = { underline = true }

-- 辅助：给颜色叠样式
local function S( color, style )
        return vim.tbl_extend( "force", { fg = color }, style or {} )
end
local function U( color )
        return { fg = color, underline = true }
end

-- 高亮表
-- 键 = Treesitter / LSP 高亮组名，值 = S(颜色, 样式)；全部 191 个类型都在这里
local function make_highlights()
        local H = {}
        -- #region 注释
        -- 捕获清单：
        --   TS   @comment                           // 与 /* */ 行注释、块注释
        --   TS   @comment.documentation             /** */ 与 /// 文档注释
        --   LSP  @lsp.type.comment                  LSP：注释 token
        --   VIM  Comment                            传统语法：注释兜底
        -- 颜色不同、单独设置：
        --   TS   @comment.error                     FIXME / BUG / ERROR 标记
        --   TS   @comment.note                      NOTE / XXX / INFO / DOCS / PERF / TEST
        --   TS   @comment.todo                      TODO / WIP 标记
        --   TS   @comment.warning                   WARNING / WARN / HACK / FIX 标记
        local cmt = S( C.comment, italic )

        H["@comment"] = cmt
        H["@comment.documentation"] = cmt
        H["@lsp.type.comment"] = cmt
        H["Comment"] = cmt

        -- 以下颜色不同，单独设置
        H["@comment.error"] = S( C.comment_error, italic )
        H["@comment.note"] = S( C.comment_note, italic )
        H["@comment.todo"] = S( C.comment_todo, bi )
        H["@comment.warning"] = S( C.comment_warn, italic )
        -- Doxygen 注释（语言专属）

        -- #endregion
        -- #region Doxygen 注释（语言专属）
        -- 捕获清单：
        --   TS   @keyword.doxygen                   @brief / @param / @return 等命令名
        --   TS   @keyword.modifier.doxygen          @param[in] 方括号里的方向修饰
        --   TS   @punctuation.delimiter.doxygen     doxygen 命令后的冒号
        --   TS   @punctuation.bracket.doxygen       doxygen 里的方括号
        --   TS   @operator.doxygen                  \a \c 等行内转义命令
        -- 颜色不同、单独设置：
        --   TS   @variable.parameter.doxygen        @param 后面的参数名
        --   TS   @variable.doxygen                  doxygen 文本里引用的变量
        --   TS   @function.doxygen                  @ref 引用的函数
        --   TS   @label.doxygen                     @name 定义的标签
        --   TS   @tag.doxygen                       doxygen 标签本身
        --   TS   @markup.italic.doxygen             行内强调 \a word
        local dox = S( C.comment, italic )

        H["@keyword.doxygen"] = dox
        H["@keyword.modifier.doxygen"] = dox
        H["@punctuation.delimiter.doxygen"] = dox
        H["@punctuation.bracket.doxygen"] = dox
        H["@operator.doxygen"] = dox

        -- 以下颜色不同，单独设置
        H["@variable.parameter.doxygen"] = S( C.doxygen_param, italic )
        H["@variable.doxygen"] = S( C.doxygen_variable, italic )
        H["@function.doxygen"] = S( C.doxygen_function, italic )
        H["@label.doxygen"] = S( C.string_special, italic )
        H["@tag.doxygen"] = S( C.doxygen_tag, italic )
        H["@markup.italic.doxygen"] = S( C.string_doc, italic )
        -- 关键字

        -- #endregion
        -- #region 关键字
        -- 捕获清单：
        --   TS   @keyword.storage                   static / const / extern / register
        --   TS   @keyword.type                      struct / class / typedef
        --   LSP  @lsp.type.selfKeyword              LSP：self / this 关键字
        --   LSP  @lsp.type.selfTypeKeyword          LSP：Self 类型关键字（Rust）
        --   LSP  @lsp.typemod.keyword.async         LSP：async 关键字
        --   LSP  @lsp.typemod.keyword.injected      LSP：注入区域的 keyword（如 HTML 里的 JS）
        --   VIM  Statement                          传统语法：语句关键字
        --   VIM  Exception                          传统语法：异常
        -- 颜色不同、单独设置：
        --   TS   @keyword                           if / for / return 等语句关键字
        --   TS   @keyword.conditional.ternary       三元运算符 ? :
        --   TS   @keyword.coroutine                 async / await / yield
        --   TS   @keyword.debug                     debugger 语句
        --   TS   @keyword.exception                 try / catch / throw
        --   TS   @keyword.function                  fn / func / def 等定义关键字
        --   TS   @keyword.import                    #include / import / use
        --   TS   @keyword.modifier                  public / private / inline / override
        --   TS   @keyword.operator                  and / or / not / sizeof（英文词形式）
        --   TS   @keyword.conditional               if / else / switch / case
        --   TS   @keyword.repeat                    for / while / do / break / continue
        --   TS   @keyword.control.default           switch 里的 default
        --   TS   @keyword.return                    return
        --   TS   @keyword.directive                 #include / #define / #pragma
        --   TS   @keyword.directive.define          #define 本身
        --   LSP  @lsp.type.keyword                  LSP：关键字
        --   LSP  @lsp.type.modifier                 LSP：修饰符（override / final）
        --   VIM  Conditional                        传统语法：if / else
        --   VIM  Repeat                             传统语法：循环
        --   VIM  Include                            传统语法：#include
        --   VIM  Define                             传统语法：#define
        --   VIM  PreCondit                          传统语法：#if / #ifdef
        local kw = S( C.white )

        H["@keyword.storage"] = kw
        H["@keyword.type"] = kw
        H["@lsp.type.selfKeyword"] = kw
        H["@lsp.type.selfTypeKeyword"] = kw
        H["@lsp.typemod.keyword.async"] = kw
        H["@lsp.typemod.keyword.injected"] = kw
        H["Statement"] = kw
        H["Exception"] = kw

        -- 以下颜色不同，单独设置
        H["@keyword"] = S( C.white, bold )
        H["@keyword.conditional.ternary"] = S( C.operator )
        H["@keyword.coroutine"] = S( C.keyword, bold )
        H["@keyword.debug"] = S( C.keyword )
        H["@keyword.exception"] = S( C.keyword_exception )
        H["@keyword.function"] = S( C.keyword )
        H["@keyword.import"] = S( C.macro, italic )
        H["@keyword.modifier"] = S( C.white, bold )
        H["@keyword.operator"] = S( C.operator )
        H["@keyword.conditional"] = S( C.keyword )   -- if / else / switch / case
        H["@keyword.repeat"]      = S( C.keyword )   -- for / while / do / break / continue
        H["@keyword.control.default"] = S( C.keyword )   -- switch 里的 default
        H["@keyword.return"] = S( C.keyword, bold )
        H["@keyword.directive"] = S( C.macro )
        H["@keyword.control.goto"] = S( C.alloc )   -- goto，与 new/delete 同色
        H["@keyword.directive.define"] = S( C.macro )
        H["@lsp.type.keyword"] = S( C.white, bold )
        H["@lsp.type.modifier"] = S( C.white, bold )
        H["Conditional"] = S( C.keyword_fn )
        H["Repeat"] = S( C.keyword_fn )
        H["Include"] = S( C.macro )
        H["Define"] = S( C.macro )
        H["PreCondit"] = S( C.macro )
        -- 预处理器 / 宏

        -- #endregion
        -- #region 预处理器 / 宏
        -- 捕获清单：
        --   TS   @preproc                           #include / #define 等指令
        --   TS   @macro                             宏名
        --   TS   @define                            #define 的名字
        --   TS   @include                           #include 的文件名
        --   LSP  @lsp.type.macro                    LSP：宏
        --   VIM  PreProc                            传统语法：预处理指令
        --   VIM  Macro                              传统语法：宏
        -- 颜色不同、单独设置：
        --   LSP  @lsp.typemod.macro.defaultLibrary  LSP：标准库宏
        local pp = S( C.macro )

        H["@preproc"] = pp
        H["@macro"] = pp
        H["@define"] = pp
        H["@include"] = pp
        H["@lsp.type.macro"] = pp
        H["PreProc"] = pp
        H["Macro"] = pp

        -- 以下颜色不同，单独设置
        H["@lsp.typemod.macro.defaultLibrary"] = S( C.string_special )
        -- 字符串

        -- #endregion
        -- #region 字符串
        -- 捕获清单：
        --   TS   @string                            "abc" 等字符串字面量
        --   TS   @string.special.path               字符串里的文件路径
        --   LSP  @lsp.type.string                   LSP：字符串 token
        --   LSP  @lsp.typemod.string.injected       LSP：注入区域的字符串
        --   VIM  String                             传统语法：字符串兜底
        -- 颜色不同、单独设置：
        --   TS   @string.documentation              文档字符串（Python docstring）
        --   TS   @string.escape                     \n \t \\ 等转义序列
        --   TS   @string.regex                      正则（旧名，同 regexp）
        --   TS   @string.regexp                     正则字面量 /.../
        --   TS   @string.special                    特殊字符串（raw string 等）
        --   TS   @string.special.symbol             符号字面量（Ruby :sym）
        --   TS   @string.special.url                字符串里的 URL
        --   LSP  @lsp.type.escapeSequence           LSP：转义序列
        --   LSP  @lsp.type.formatSpecifier          LSP：printf 格式符
        --   LSP  @lsp.type.regexp                   LSP：正则字面量
        --   VIM  SpecialChar                        传统语法：转义字符
        local str = S( C.string )

        H["@string"] = str
        H["@string.special.path"] = str
        H["@lsp.type.string"] = str
        H["@lsp.typemod.string.injected"] = str
        H["String"] = str

        -- 以下颜色不同，单独设置
        H["@string.documentation"] = S( C.string_doc )
        H["@string.escape"] = S( C.string_escape )
        H["@string.regex"] = S( C.string_regex )
        H["@string.regexp"] = S( C.string_regex )
        H["@string.special"] = S( C.string_special )
        H["@string.special.symbol"] = S( C.string_special )
        H["@string.special.url"] = U( C.macro )
        H["@lsp.type.escapeSequence"] = S( C.white )
        H["@lsp.type.formatSpecifier"] = S( C.white )
        H["@lsp.type.regexp"] = S( C.white )
        H["SpecialChar"] = S( C.string_special )
        -- 字符 / 数字 / 布尔

        -- #endregion
        -- #region 字符 / 数字 / 布尔
        -- 捕获清单：
        --   TS   @number                            整数字面量
        --   TS   @number.float                      浮点字面量
        --   TS   @boolean                           true / false
        --   LSP  @lsp.type.number                   LSP：数字
        --   LSP  @lsp.type.boolean                  LSP：布尔值
        --   VIM  Number                             传统语法：数字
        --   VIM  Float                              传统语法：浮点
        --   VIM  Boolean                            传统语法：布尔
        -- 颜色不同、单独设置：
        --   TS   @character                         'a' 字符字面量
        --   TS   @character.printf                  printf 格式符 %d %s
        --   TS   @character.special                 \n \t 等特殊字符
        --   VIM  Character                          传统语法：字符
        local num = S( C.white )

        H["@number"] = num
        H["@number.float"] = num
        H["@boolean"] = num
        H["@lsp.type.number"] = num
        H["@lsp.type.boolean"] = num
        H["Number"] = num
        H["Float"] = num
        H["Boolean"] = num

        -- 以下颜色不同，单独设置
        H["@character"] = S( C.string )
        H["@character.printf"] = S( C.string_special )
        H["@character.special"] = S( C.string_special )
        H["Character"] = S( C.string )
        -- 函数 / 方法

        -- #endregion
        -- #region 函数 / 方法
        -- 捕获清单：
        --   TS   @function.call                     函数调用（foo()）
        --   TS   @function.method.call              方法调用
        --   TS   @method.call                       方法调用（旧名）
        --   TS   @function.builtin                  内置函数（print / len）
        --   TS   @constructor                       构造函数 / 类型构造调用
        --   TS   @constructor.tsx                   TSX 组件名
        --   LSP  @lsp.typemod.function.defaultLibrary LSP：标准库函数
        --   LSP  @lsp.typemod.method.defaultLibrary LSP：标准库方法
        --   VIM  Identifier                         传统语法：标识符
        -- 颜色不同、单独设置：
        --   TS   @function.macro                    宏函数
        --   TS   @function                          函数定义（void foo() {...}）
        --   TS   @function.method                   方法定义
        --   TS   @method                            方法（旧名）
        --   LSP  @lsp.type.function                 LSP：函数
        --   LSP  @lsp.type.method                   LSP：方法
        --   VIM  Function                           传统语法：函数
        local fn = S( C.white )

        H["@function.call"] = fn
        H["@function.method.call"] = fn
        H["@method.call"] = fn
        H["@function.builtin"] = fn
        H["@constructor"] = fn
        H["@constructor.tsx"] = fn
        H["@lsp.typemod.function.defaultLibrary"] = fn
        H["@lsp.typemod.method.defaultLibrary"] = fn
        H["Identifier"] = fn

        -- 以下颜色不同，单独设置
        H["@function.macro"] = S( C.macro )
        H["@function"] = S( C.white, bold )
        H["@function.method"] = S( C.white, bi )
        H["@method"] = S( C.white, bold )
        H["@lsp.type.function"] = {}   -- 清空：交给 Treesitter 的 @function / @function.call
        H["@lsp.type.method"] = {}   -- 清空：同上（LSP 令牌无法区分定义与调用）
        H["Function"] = S( C.function_def, bold )
        -- 类型

        -- #endregion
        -- #region 类型
        -- 捕获清单：
        --   TS   @type                              类型名
        --   TS   @type.builtin                      内置类型 int / char / float
        --   TS   @type.definition                   类型定义（typedef / using）
        --   TS   @type.qualifier                    const / volatile / restrict
        --   TS   @enum                              枚举类型名
        --   TS   @enum.member                       枚举成员
        --   LSP  @lsp.type.builtinType              LSP：内置类型
        --   LSP  @lsp.type.class                    LSP：类
        --   LSP  @lsp.type.enum                     LSP：枚举
        --   LSP  @lsp.type.enumMember               LSP：枚举成员
        --   LSP  @lsp.type.generic                  LSP：泛型参数
        --   LSP  @lsp.type.interface                LSP：接口
        --   LSP  @lsp.type.lifetime                 LSP：生命周期（Rust 'a）
        --   LSP  @lsp.type.struct                   LSP：结构体
        --   LSP  @lsp.type.type                     LSP：类型
        --   LSP  @lsp.type.typeAlias                LSP：类型别名
        --   LSP  @lsp.typemod.class.defaultLibrary  LSP：标准库类
        --   LSP  @lsp.typemod.enum.defaultLibrary   LSP：标准库枚举
        --   LSP  @lsp.typemod.enumMember.defaultLibrary LSP：标准库枚举成员
        --   LSP  @lsp.typemod.struct.defaultLibrary LSP：标准库结构体
        --   LSP  @lsp.typemod.type.defaultLibrary   LSP：标准库类型
        --   LSP  @lsp.typemod.typeAlias.defaultLibrary LSP：标准库类型别名
        --   VIM  Type                               传统语法：类型
        --   VIM  StorageClass                       传统语法：存储类
        --   VIM  Structure                          传统语法：结构体
        --   VIM  Typedef                            传统语法：typedef
        -- 颜色不同、单独设置：
        --   LSP  @lsp.type.typeParameter            LSP：类型参数
        local ty = S( C.white )

        H["@type"] = ty
        H["@type.builtin"] = ty
        H["@type.definition"] = ty
        H["@type.qualifier"] = ty
        H["@enum"] = ty
        H["@enum.member"] = ty
        H["@lsp.type.builtinType"] = ty
        H["@lsp.type.class"] = ty
        H["@lsp.type.enum"] = ty
        H["@lsp.type.enumMember"] = ty
        H["@lsp.type.generic"] = ty
        H["@lsp.type.interface"] = ty
        H["@lsp.type.lifetime"] = ty
        H["@lsp.type.struct"] = ty
        H["@lsp.type.type"] = ty
        H["@lsp.type.typeAlias"] = ty
        H["@lsp.typemod.class.defaultLibrary"] = ty
        H["@lsp.typemod.enum.defaultLibrary"] = ty
        H["@lsp.typemod.enumMember.defaultLibrary"] = ty
        H["@lsp.typemod.struct.defaultLibrary"] = ty
        H["@lsp.typemod.type.defaultLibrary"] = ty
        H["@lsp.typemod.typeAlias.defaultLibrary"] = ty
        H["Type"] = ty
        H["StorageClass"] = ty
        H["Structure"] = ty
        H["Typedef"] = ty

        -- 以下颜色不同，单独设置
        H["@lsp.type.typeParameter"] = S( C.white )
        -- 变量

        -- #endregion
        -- #region 变量
        -- 捕获清单：
        --   TS   @variable                          普通变量
        --   TS   @variable.builtin                  内置变量 self / this
        --   TS   @variable.member                   成员访问 obj.field
        --   LSP  @lsp.type.variable                 LSP：变量
        --   LSP  @lsp.typemod.variable.callable     LSP：可调用变量
        --   LSP  @lsp.typemod.variable.defaultLibrary LSP：标准库变量
        --   LSP  @lsp.typemod.variable.injected     LSP：注入区域的变量
        --   LSP  @lsp.typemod.variable.static       LSP：静态变量
        -- 颜色不同、单独设置：
        --   TS   @variable.parameter                函数参数
        --   TS   @variable.parameter.builtin        内置参数（Lua 的 ...）
        --   LSP  @lsp.type.parameter                LSP：参数
        local var = S( C.white )

        H["@variable"] = var
        H["@variable.builtin"] = var
        H["@variable.member"] = var
        H["@lsp.type.variable"] = var
        H["@lsp.typemod.variable.callable"] = var
        H["@lsp.typemod.variable.defaultLibrary"] = var
        H["@lsp.typemod.variable.injected"] = var
        H["@lsp.typemod.variable.static"] = S( C.grey )

        -- 以下颜色不同，单独设置
        H["@variable.parameter"] = S( C.white )
        H["@variable.parameter.builtin"] = S( C.white )
        H["@lsp.type.parameter"] = S( C.white )
        -- 常量 / 属性 / 模块

        -- #endregion
        -- #region 常量 / 属性 / 模块
        -- 捕获清单：
        --   TS   @constant                          常量
        --   TS   @constant.builtin                  内置常量 nil / nullptr
        --   TS   @property                          对象属性
        --   TS   @module                            模块名
        --   TS   @module.builtin                    内置模块
        --   TS   @namespace                         命名空间
        --   TS   @namespace.builtin                 内置命名空间 std
        --   LSP  @lsp.type.event                    LSP：事件
        --   LSP  @lsp.type.namespace                LSP：命名空间
        --   LSP  @lsp.type.namespace.python         LSP：Python 的命名空间
        --   LSP  @lsp.type.property                 LSP：属性
        --   VIM  Constant                           传统语法：常量
        -- 颜色不同、单独设置：
        --   TS   @constant.macro                    宏形式的常量
        --   VIM  Special                            传统语法：特殊符号
        local cst = S( C.white )

        H["@constant"]                  = S( C.grey )
        H["@constant.builtin"]          = S( C.grey )
        H["@property"]                  = cst
        H["@module"]                    = cst
        H["@module.builtin"]            = cst
        H["@namespace"]                 = cst
        H["@namespace.builtin"]         = cst
        H["@lsp.type.event"]            = cst
        H["@lsp.type.namespace"]        = cst
        H["@lsp.type.namespace.python"] = cst
        H["@lsp.type.property"]         = cst
        H["Constant"]                   = S( C.grey )

        -- 以下颜色不同，单独设置
        H["@constant.macro"] = S( C.macro )
        H["Special"] = S( C.string_special )
        -- 标签 / 装饰器

        -- #endregion
        -- #region 标签 / 装饰器
        -- 捕获清单：
        --   TS   @tag                               HTML/XML 标签名
        --   TS   @tag.attribute                     标签属性名
        --   TS   @tag.builtin                       内置标签
        --   TS   @tag.delimiter                     标签的 < > </>
        --   TS   @tag.delimiter.tsx                 TSX 标签的 < >
        --   TS   @tag.javascript                    JSX 标签
        --   TS   @tag.tsx                           TSX 标签
        --   TS   @label                             跳转标签（一般语言）
        --   TS   @label.goto                        goto 标签
        --   TS   @attribute                         属性 / 注解（@Override）
        --   TS   @attribute.builtin                 内置属性
        --   TS   @decorator                         @decorator（Python / TypeScript）
        --   TS   @annotation                        注解（Java / Kotlin）
        --   LSP  @lsp.type.decorator                LSP：装饰器
        --   LSP  @lsp.type.deriveHelper             LSP：derive 宏辅助（Rust）
        local tag = S( C.white )

        H["@tag"] = tag
        H["@tag.attribute"] = tag
        H["@tag.builtin"] = tag
        H["@tag.delimiter"] = tag
        H["@tag.delimiter.tsx"] = tag
        H["@tag.javascript"] = tag
        H["@tag.tsx"] = tag
        H["@label"] = tag
        H["@label.goto"] = S( C.alloc )   -- goto 标签，与 new/delete 同色
        H["@attribute"] = tag
        H["@attribute.builtin"] = tag
        H["@decorator"] = tag
        H["@annotation"] = tag
        H["@lsp.type.decorator"] = tag
        H["@lsp.type.deriveHelper"] = tag
        -- 运算符

        -- #endregion
        -- #region 运算符
        -- 捕获清单：
        --   TS   @operator                          通用运算符兜底
        --   LSP  @lsp.type.operator                 LSP：运算符
        --   VIM  Operator                           传统语法：运算符
        -- 颜色不同、单独设置：
        --   TS   @operator.arithmetic               + - * / %
        --   TS   @operator.comparison               == != < > <= >= <=>
        --   TS   @operator.logical                  && ||
        --   TS   @operator.bitwise                  & | ^ << >>
        --   TS   @operator.assignment               = += -= 等（含变量初始化与默认参数）
        --   TS   @operator.unary                    ! ~ - + 及解引用 * / 取地址 &
        --   TS   @operator.member                   ->
        --   TS   @operator.update                   ++ --
        --   TS   @operator.sizeof                   sizeof / alignof
        --   TS   @operator.alloc                    new / delete
        --   TS   @operator.ternary                  ? 与 :
        --   TS   @operator.scope                    ::
        --   TS   @operator.dot                      成员访问 .
        --   TS   @operator.init                     构造函数初始化列表的 :
        --   TS   @operator.destructor               析构函数 ~
        --   TS   @operator.subscript                [ ]
        --   TS   @operator.declarator               声明里的 * / &（int *p、int &r）
        --   LSP  @lsp.typemod.operator.injected     LSP：注入区域的运算符
        local op = S( C.operator )

        H["@operator"] = S( C.white )
        H["@lsp.type.operator"] = S( C.white )
        H["Operator"] = S( C.white )

        -- 以下颜色不同，单独设置
        H["@operator.arithmetic"] = S( C.white )   -- + - * / %
        H["@operator.comparison"] = S( C.white )   -- == != < > <= >= <=>
        H["@operator.logical"] = S( C.operator )   -- && ||
        H["@operator.bitwise"] = S( C.white )   -- & | ^ << >>
        H["@operator.assignment"] = S( C.white )   -- = += -= ...
        H["@operator.unary"] = S( C.operator )   -- ! ~ - + * &
        H["@operator.member"] = S( C.white )   -- ->
        H["@operator.update"] = S( C.white )   -- ++ --
        H["@operator.sizeof"] = S( C.white )   -- sizeof alignof（原 keyword.operator）
        H["@operator.alloc"] = S( C.alloc )   -- new delete（原 keyword.operator）
        H["@operator.ternary"] = S( C.operator )   -- ? :（原 keyword.conditional.ternary）
        H["@operator.scope"] = S( C.white )      -- ::（原 punctuation.delimiter）
        H["@operator.dot"] = S( C.white )      -- .（原 punctuation.delimiter）
        H["@operator.init"] = S( C.white )      -- 初始化列表 :（原 punctuation.delimiter）
        H["@operator.destructor"] = S( C.white )      -- ~（原 punctuation.delimiter）
        H["@operator.subscript"] = S( C.white )      -- [ ]（原 punctuation.bracket）
        H["@operator.declarator"] = S( C.operator )   -- 声明里的 * &（int *p / int &r）
        H["@lsp.typemod.operator.injected"] = S( C.white )
        -- 标点

        -- #endregion
        -- #region 标点
        -- 捕获清单：
        --   TS   @punctuation                       通用标点兜底
        --   TS   @punctuation.bracket               () [] {}
        --   TS   @punctuation.delimiter             , ; . :
        --   TS   @punctuation.special               特殊标点（模板 `` 等）
        --   TS   @punctuation.special.markdown      Markdown 行内代码 `
        --   VIM  Delimiter                          传统语法：分隔符
        -- 颜色不同、单独设置：
        --   VIM  SpecialComment                     传统语法：特殊注释
        local punct = S( C.white )

        H["@punctuation"] = punct
        H["@punctuation.bracket"] = punct
        H["@punctuation.delimiter"] = punct
        H["@punctuation.special"] = punct
        H["@punctuation.special.markdown"] = punct
        H["Delimiter"] = punct

        -- 以下颜色不同，单独设置
        H["SpecialComment"] = S( C.comment, italic )
        -- 标记 / Markdown / 提示

        -- #endregion
        -- #region 标记 / Markdown / 提示
        -- 捕获清单：
        --   TS   @markup.strong                     **粗体**
        --   TS   @markup.heading                    Markdown / vimdoc 标题
        --   TS   @markup.heading.1                  一级标题
        --   TS   @markup.heading.2                  二级标题
        --   TS   @markup.heading.3                  三级标题
        --   TS   @markup.heading.4                  四级标题
        --   TS   @markup.heading.5                  五级标题
        --   TS   @markup.heading.6                  六级标题
        --   TS   @markup.heading.1.markdown         Markdown 一级标题
        --   TS   @markup.heading.2.markdown         Markdown 二级标题
        --   TS   @markup.heading.3.markdown         Markdown 三级标题
        --   TS   @markup.heading.4.markdown         Markdown 四级标题
        --   TS   @markup.heading.5.markdown         Markdown 五级标题
        --   TS   @markup.heading.6.markdown         Markdown 六级标题
        --   TS   @markup.heading.7.markdown         Markdown 七级标题
        --   TS   @markup.heading.8.markdown         Markdown 八级标题
        --   TS   @markup.list.markdown              Markdown 的 - * 1.
        --   VIM  Title                              传统语法：标题
        -- 颜色不同、单独设置：
        --   TS   @markup                            通用标记兜底
        --   TS   @markup.italic                     *斜体*
        --   TS   @markup.emphasis                   *斜体*
        --   TS   @markup.strikethrough              ~~删除线~~
        --   TS   @markup.underline                  下划线
        --   TS   @markup.heading.1.delimiter.vimdoc vimdoc 一级标题的分隔线
        --   TS   @markup.heading.2.delimiter.vimdoc vimdoc 二级标题的分隔线
        --   TS   @markup.quote                      > 引用块
        --   TS   @markup.math                       $公式$ / $$块公式$$
        --   TS   @markup.raw                        行内代码 `x`
        --   TS   @markup.raw.block                  ```代码块```
        --   TS   @markup.raw.markdown_inline        Markdown 行内代码
        --   TS   @markup.link                       链接整体 [text](url)
        --   TS   @markup.link.label                 链接文字部分
        --   TS   @markup.link.label.symbol          引用式链接的标签
        --   TS   @markup.link.url                   链接地址部分
        --   TS   @markup.list                       列表项符号
        --   TS   @markup.list.checked               [x] 已完成
        --   TS   @markup.list.unchecked             [ ] 未完成
        --   TS   @markup.environment                LaTeX \begin{}...\end{}
        --   TS   @markup.environment.name           LaTeX 环境名
        local mk = S( C.white, bold )

        H["@markup.strong"] = mk
        H["@markup.heading"] = mk
        H["@markup.heading.1"] = mk
        H["@markup.heading.2"] = mk
        H["@markup.heading.3"] = mk
        H["@markup.heading.4"] = mk
        H["@markup.heading.5"] = mk
        H["@markup.heading.6"] = mk
        H["@markup.heading.1.markdown"] = mk
        H["@markup.heading.2.markdown"] = mk
        H["@markup.heading.3.markdown"] = mk
        H["@markup.heading.4.markdown"] = mk
        H["@markup.heading.5.markdown"] = mk
        H["@markup.heading.6.markdown"] = mk
        H["@markup.heading.7.markdown"] = mk
        H["@markup.heading.8.markdown"] = mk
        H["@markup.list.markdown"] = mk
        H["Title"] = mk

        -- 以下颜色不同，单独设置
        H["@markup"] = S( C.white )
        H["@markup.italic"] = S( C.white, italic )
        H["@markup.emphasis"] = S( C.white, italic )
        H["@markup.strikethrough"] = { fg = C.white, strikethrough = true }
        H["@markup.underline"] = S( C.white, under )
        H["@markup.heading.1.delimiter.vimdoc"] = S( C.vimdoc_hidden )
        H["@markup.heading.2.delimiter.vimdoc"] = S( C.vimdoc_hidden, under )
        H["@markup.quote"] = S( C.white, italic )
        H["@markup.math"] = S( C.white )
        H["@markup.raw"] = S( C.white )
        H["@markup.raw.block"] = S( C.white )
        H["@markup.raw.markdown_inline"] = S( C.white )
        H["@markup.link"] = S( C.white )
        H["@markup.link.label"] = S( C.white )
        H["@markup.link.label.symbol"] = S( C.white )
        H["@markup.link.url"] = S( C.white, under )
        H["@markup.list"] = S( C.white )
        H["@markup.list.checked"] = S( C.white )
        H["@markup.list.unchecked"] = S( C.white )
        H["@markup.environment"] = S( C.white )
        H["@markup.environment.name"] = S( C.white )
        -- 差异 (Diff)

        -- #endregion
        -- #region 差异 (Diff)
        -- 捕获清单：
        --   TS   @diff.plus                         diff 新增行
        --   TS   @diff.minus                        diff 删除行
        --   TS   @diff.delta                        diff 修改行
        local diff = S( C.white )

        H["@diff.plus"] = diff
        H["@diff.minus"] = diff
        H["@diff.delta"] = diff
        -- 经典语法组 / 其他

        -- #endregion
        -- #region 经典语法组 / 其他
        -- 捕获清单：
        --   VIM  Label                              传统语法：goto 标签
        --   VIM  Keyword                            传统语法：关键字兜底
        --   VIM  Tag                                传统语法：标签
        --   VIM  Debug                              传统语法：debug 语句
        -- 颜色不同、单独设置：
        --   VIM  BlinkIndent                        缩进竖线
        --   VIM  BlinkIndentDeep                    深层缩进竖线
        local cls = S( C.white )

        H["Label"] = cls
        H["Keyword"] = cls
        H["Tag"] = cls
        H["Debug"] = cls

        -- 以下颜色不同，单独设置
        H["BlinkIndent"] = S( C.indent_line )
        H["BlinkIndentDeep"] = S( C.indent_line_deep )


        -- #endregion
        return H
end
local H = make_highlights()

-- 只铺语法层：不改背景 / UI，纯粹在现有 colorscheme 之上覆盖语法组
function M.apply_syntax()
        for name, spec in pairs( H ) do
                vim.api.nvim_set_hl( 0, name, spec )
        end
end

-- 完整应用：确保底座是 tokyonight-night，再叠语法层
function M.apply()
        if vim.g.colors_name ~= M.base.colors_name then
                vim.cmd( "colorscheme " .. M.base.colors_name )
        end
        M.apply_syntax()
end


return M
