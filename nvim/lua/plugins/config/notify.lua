---- nvim-notify：接管 vim.notify，带图标、历史与堆叠 ---------------------------------------------
---- 替代 snacks.notifier。样式取「淡入 + 自动消失」，与原来的 compact 风格最接近。

local ok, notify = pcall( require, "notify" )
if not ok then
        vim.notify( "[plugins] nvim-notify 未安装，运行 :Syu 下载", vim.log.levels.WARN )
        return
end

notify.setup( {
        stages   = "fade_in_slide_out",
        timeout  = 3000,
        max_width = 60,
        render   = "compact",
        ---- 只有 warn / error 才进历史，避免刷屏 --------------------------------------------
        on_open  = nil,
        background_colour = "Normal",
} )

vim.notify = notify
