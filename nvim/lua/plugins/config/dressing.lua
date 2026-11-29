---- dressing.nvim：美化 vim.ui.input / vim.ui.select ----------------------------------------------
---- 替代 snacks.input。任何调用 vim.ui.input / vim.ui.select 的插件都会自动用上。

local ok, dressing = pcall( require, "dressing" )
if not ok then
        vim.notify( "[plugins] dressing.nvim 未安装，运行 :Syu 下载", vim.log.levels.WARN )
        return
end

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
