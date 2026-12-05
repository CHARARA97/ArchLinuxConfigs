-- gitsigns：git 状态标记 + hunk 操作。
-- signs 列显示增删改；:Gitsigns blame_line 看行 blame；:Gitsigns preview_hunk 预览改动。
-- 不设键位：<leader>g 前缀已被标签页占用，需要时自己往 config/keymaps/ 加。

local gitsigns = require( "gitsigns" )
gitsigns.setup( {
        signs = {
                add          = { text = "▎" },
                change       = { text = "▎" },
                delete       = { text = "" },
                topdelete    = { text = "" },
                changedelete = { text = "▎" },
                untracked    = { text = "▎" },
        },

        signcolumn = true,   -- 用独立列，不挤占 number
        numhl      = false,
        linehl     = false,

        -- 只有显式调用才显示行内 blame（不自动挂 virt_text，省性能）
        current_line_blame = false,
        current_line_blame_opts = {
                virt_text = true,
                virt_text_pos = "eol",
                delay = 1000,
        },

        watch_gitdir = { follow_files = true },
        attach_to_untracked = true,
        update_debounce = 100,
        max_file_length = 40000,   -- 超过就不挂 signs（大文件省性能）

        preview_config = { border = "rounded", style = "minimal", relative = "cursor", row = 0, col = 1 },
} )
