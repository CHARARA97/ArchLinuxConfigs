-- notify：接管 vim.notify，带图标、历史与堆叠。

local notify = require( "notify" )
notify.setup( {
        stages   = "fade_in_slide_out",
        timeout  = 3000,
        max_width = 60,
        render   = "compact",
        on_open  = nil,
        background_colour = "Normal",
} )

vim.notify = notify
