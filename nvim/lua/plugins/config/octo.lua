---- octo.nvim：在 nvim 里看 / 操作 GitHub 的 issue 与 PR -----------------------------------------
---- 替代 snacks.gh（原模块只给 picker 供数据，没开 picker 时等于空转）。
----
---- 为什么懒加载：octo 启动要 22ms（其中 octo.pickers.telescope.provider 一项就 10.8ms），
---- 而它只在你要看 PR / issue 时才用得上。所以 packages.lua 里给它 load = false，
---- 首次执行 :Gh 时才会 packadd + setup。
----
---- 入口：:Gh            命令面板
----       :Gh pr list    列 PR
----       :Gh issue list 列 issue
----       :Gh review     开始 review
---- 前提：已 `gh auth login`（本机已登录 CHARARA97）。
---- octo 只在自己的 buffer 里绑 <localleader> 键位，不污染普通 buffer。

local ready = false

vim.api.nvim_create_user_command( "Gh", function( args )
        if not ready then
                local ok_pack = pcall( vim.cmd.packadd, "octo.nvim" )
                if not ok_pack then
                        vim.notify( "[plugins] octo.nvim 未安装，运行 :Syu 下载", vim.log.levels.WARN )
                        return
                end
                local ok, octo = pcall( require, "octo" )
                if not ok then
                        vim.notify( "[plugins] octo 加载失败: " .. tostring( octo ), vim.log.levels.ERROR )
                        return
                end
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
end, { nargs = "*", bang = true, desc = "GitHub（octo.nvim，懒加载）：:Gh pr list / :Gh issue list" } )
