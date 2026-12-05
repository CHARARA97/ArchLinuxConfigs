-- dressing：美化 vim.ui.input / vim.ui.select。
-- 任何调用这两个 API 的插件都会自动用上。

local dressing = require( "dressing" )
dressing.setup( {
        input = {
                enabled   = true,
                border    = "rounded",
                win_options = { winhighlight = "Normal:Normal,FloatBorder:FloatBorder" },
        },
        select = {
                enabled     = true,
                backend     = { "telescope", "builtin" },   -- 有 telescope 就用它
                trim_filter_results = true,
        },
} )
