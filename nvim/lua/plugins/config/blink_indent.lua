---- blink.indent：缩进竖线 ----------------------------------------------------------------------
---- 只保留「静态竖线」这一件事，关掉了它自带的其他能力：
----   scope       当前缩进层级的高亮（会随光标变，属于花哨部分）
----   mappings    textobject（ii / ai）与 [i ]i 跳转（属于与其他功能集成）
---- 线条颜色由主题里的 BlinkIndent 组提供（插件本身不给默认色，所以必须配，否则看不见）。

local ok, indent = pcall( require, "blink.indent" )
if not ok then
        vim.notify( "[plugins] blink.indent 未安装，运行 :Syu 下载", vim.log.levels.WARN )
        return
end

indent.setup( {
        ---- 静态竖线 ------------------------------------------------------------------------
        static = {
                enabled  = true,
                char     = "│",       -- 细线；插件默认是 ▎（粗条）
                priority = 1,

                ---- 按「缩进层数」取色：插件调用 get_rainbow_hl(level, highlights)，
                ---- 等价于 highlights[level % #highlights + 1]，数组长度 = 循环周期。
                ---- level 从 0 开始（顶格 = 0），所以下表数组元素的对应关系是：
                ----   [1] 顶格   [2] 第 1 级缩进   [3] 第 2 级   [4] 第 3 级 ...
                ---- 想让「超过 N 级变色」，就前 N+1 个用浅色、后面全用深色，长度取够用的深度。
                ---- 注意：层级 = 缩进空格数 / 'shiftwidth'（当前全局是 8）。
                highlights = {
                        "BlinkIndent",     -- 顶格
                        "BlinkIndent",     -- 第 1 级
                        "BlinkIndent",     -- 第 2 级
                        "BlinkIndent",     -- 第 3 级
                        "BlinkIndent",     -- 第 4 级
                        "BlinkIndentDeep", -- 第 5 级
                        "BlinkIndentDeep", -- 第 6 级
                        "BlinkIndentDeep", -- 第 7 级
                        "BlinkIndentDeep", -- 第 5 级
                        "BlinkIndentDeep", -- 第 6 级
                        "BlinkIndentDeep", -- 第 7 级
                        "BlinkIndentDeep", -- 第 5 级
                        "BlinkIndentDeep", -- 第 6 级
                        "BlinkIndentDeep", -- 第 7 级
                },
        },

        ---- 当前层级高亮：关 ----------------------------------------------------------------
        scope = {
                enabled = false,
        },

        ---- textobject / motion：全部关掉（留空字符串即禁用）---------------------------------
        mappings = {
                object_scope            = "",
                object_scope_with_border = "",
                goto_top                = "",
                goto_bottom             = "",
        },

        ---- 不在这些地方画线（沿用插件默认，这里写出来方便你改）------------------------------
        blocked = {
                buftypes = { include_defaults = true },   -- terminal / quickfix / nofile / prompt
                filetypes = { include_defaults = true },  -- lspinfo / packer / checkhealth / help /
                                                          -- man / gitcommit / dashboard / 空
        },
} )
