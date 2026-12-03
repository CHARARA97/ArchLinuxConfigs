local telescope = require( "telescope" )
local act = require( "telescope.actions" )

---- live_grep：选中跳转后，把本次搜索词写进 `/` 并开启 hlsearch --------------------------------
---- 效果：跳过去之后当前 buffer 里该词的所有出现都会高亮，且 n / N 能直接翻。
---- 用 \V（very nomagic）让整个模式按字面量匹配，避免搜索词里的 . * [ 之类被当成正则。
local function grep_highlight_after_select( prompt_bufnr )
        local state = require( "telescope.actions.state" )
        local term = state.get_current_line()   -- prompt 里的搜索词

        act.select_default( prompt_bufnr )      -- 保持原来的跳转行为

        if not term or term == "" then return end
        vim.fn.setreg( "/", "\\V" .. term:gsub( "\\", "\\\\" ) )
        vim.o.hlsearch = true
end

telescope.setup(
        {
                defaults =
                {
                        mappings =
                        {
                                i =
                                {
                                        ["<C-j>"] = act.move_selection_next,
                                        ["<C-k>"] = act.move_selection_previous,
                                        ["<C-q>"] = act.send_selected_to_qflist + act.open_qflist,
                                },
                        },
                        layout_strategy = "horizontal",
                        layout_config = { prompt_position = "top" },
                        sorting_strategy = "ascending",
                        winblend = 0,
                },

                pickers =
                {
                        ---- 只对 live_grep 生效，不影响 find_files / buffers 等其他 picker ----------
                        live_grep =
                        {
                                attach_mappings = function( _, map )
                                        -- { "i", "n" }：prompt 里和结果列表里按 <CR> 都触发
                                        map( { "i", "n" }, "<CR>", grep_highlight_after_select )
                                        return true   -- 其余默认映射照常工作
                                end,
                        },
                },
        }
)
