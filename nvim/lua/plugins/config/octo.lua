-- octo：在 nvim 里看 / 操作 GitHub 的 issue 与 PR。
-- 入口：:Gh            命令面板
--       :Gh pr list    列 PR
--       :Gh issue list 列 issue
--       :Gh review     开始 review
-- 前提：已 `gh auth login`。octo 只在自己的 buffer 里绑 <localleader>，不污染普通 buffer。
--
-- 加载时机：packages.lua 里的 packadd 只把路径加进 runtimepath（octo 没有 plugin/ 目录，
-- 不 source 任何东西），所以启动零开销。真正的 22ms 发生在首次 :Gh 的 require("octo")。

local ready = false

vim.api.nvim_create_user_command( "Gh", function( args )
        if not ready then
                vim.cmd.packadd( "octo.nvim" )
                local octo = require( "octo" )
                octo.setup( {
                        picker         = "telescope",
                        enable_builtin = true,
                        default_remote = { "origin", "upstream" },
                        suppress_missing_scope = { projects_v2 = true, projects_v1 = true },
                        ui = { border = "rounded", use_status_column = false },
                } )
                ready = true
        end

        local sub = vim.trim( args.args or "" )
        vim.cmd( "Octo" .. ( sub ~= "" and ( " " .. sub ) or "" ) )
end, { nargs = "*", bang = true, desc = "GitHub（octo.nvim）：:Gh pr list / :Gh issue list" } )
