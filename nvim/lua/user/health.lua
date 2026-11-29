---- :checkhealth user —— 一键看配置的「体检」结果 -------------------------------------------------

local M = {}

local function executables()
        return vim.fn.executable( "nvim" ) == 1
end

function M.check()
        local h = vim.health or require( "vim.health" )

        ---- 1. 版本 ------------------------------------------------------------------------------
        h.start( "Neovim 版本" )
        if vim.fn.has( "nvim-0.12" ) == 1 then
                local v = vim.version()
                h.ok( string.format( "Neovim %d.%d.%d（满足 vim.pack 与 lsp/ 目录发现的要求）",
                        v.major, v.minor, v.patch ) )
        else
                h.error( "需要 Neovim >= 0.12：本配置用到 vim.pack 与 lsp/<name>.lua 自动发现" )
        end

        ---- 2. 插件 ------------------------------------------------------------------------------
        h.start( "插件（vim.pack）" )
        local ok_get, plugins = pcall( vim.pack.get, nil, { info = false } )
        if not ok_get then plugins = {} end
        local missing = {}
        for _, p in ipairs( plugins ) do
                if not vim.uv.fs_stat( p.path ) then
                        missing[#missing + 1] = p.spec.name
                end
        end
        if #plugins == 0 then
                h.error( "没有取到任何 vim.pack 插件，检查 lua/packages.lua 是否被执行" )
        elseif #missing == 0 then
                h.ok( "已安装 " .. #plugins .. " 个插件" )
        else
                h.error( "缺失插件: " .. table.concat( missing, ", " ) .. "（:Syu 重新下载）" )
        end

        ---- 3. LSP ------------------------------------------------------------------------------
        h.start( "LSP" )
        local ok_lsp, lsp_mod = pcall( require, "lsp" )
        local servers = ( ok_lsp and lsp_mod and lsp_mod.servers ) or {}
        if #servers == 0 then
                h.error( "取不到启用名单，检查 lua/lsp/init.lua 是否导出 servers" )
        end
        local mason_set, local_set = {}, {}
        for _, n in ipairs( ( ok_lsp and lsp_mod and lsp_mod.mason ) or {} ) do
                mason_set[n] = true
        end
        for _, n in ipairs( ( ok_lsp and lsp_mod and lsp_mod.local_servers ) or {} ) do
                local_set[n] = true
        end

        ---- 哪些服务器已被 mason 装好：mason-lspconfig 有现成 API，别自己猜 -------------------
        ---- （cmd 是函数的服务器没法用 executable() 判断，必须靠这个）----------------------------
        local mason_installed = {}
        local ok_mls, mls = pcall( require, "mason-lspconfig" )
        if ok_mls and type( mls.get_installed_servers ) == "function" then
                for _, srv in ipairs( mls.get_installed_servers() ) do
                        mason_installed[srv] = true
                end
        end

        local absent = {}
        for _, name in ipairs( servers ) do
                local cfg = vim.lsp.config[name]
                local cmd = cfg and cfg.cmd
                local exe = ( type( cmd ) == "table" ) and cmd[1] or nil

                if mason_installed[name] then
                        h.ok( name .. " → mason ✓" )
                elseif exe and vim.fn.executable( exe ) == 1 then
                        h.ok( name .. " → " .. exe )
                elseif local_set[name] then
                        absent[#absent + 1] = name
                        h.warn( name .. ": 未安装 → 系统包管理器装 " ..
                                tostring( exe ) .. "（本仓库自写配置，mason 不管）" )
                elseif mason_set[name] then
                        absent[#absent + 1] = name
                        h.warn( name .. ": 未安装 → :LspInstall " .. name )
                elseif type( cmd ) == "function" then
                        absent[#absent + 1] = name
                        h.warn( name .. ": 未安装（lspconfig 用动态命令）→ 用系统包管理器装" )
                else
                        absent[#absent + 1] = name
                        h.warn( name .. ": 未安装 → 用系统包管理器装 " .. tostring( exe ) )
                end
        end

        ---- mason 的 bin 是否进 PATH：决定 mason 装的可执行文件能不能被找到 -------------------
        if next( mason_set ) then
                local mason_bin = vim.fn.stdpath( "data" ) .. "/mason/bin"
                if ( vim.env.PATH or "" ):find( mason_bin, 1, true ) then
                        h.ok( "mason/bin 已在 PATH" )
                else
                        h.warn( "mason/bin 不在 PATH（检查 lua/plugins/config/mason.lua 是否已 setup）" )
                end
        end

        if #absent > 0 then
                h.info( "共 " .. #absent .. " 个服务器尚未安装：" .. table.concat( absent, ", " ) )
                h.info( "mason 管的用 :LspInstall <名字>；其余用系统包管理器" )
        end
        h.info( "键位：内建 gra/grn/grr/gri/grt/grx/gO/K，本配置只补 gd/gD" )

        ---- 4. Treesitter parser -----------------------------------------------------------------
        h.start( "Treesitter parser" )
        local langs = {
                "c", "cpp", "lua", "vim", "vimdoc", "query", "python", "rust", "bash",
                "javascript", "typescript", "html", "css", "json", "yaml", "toml",
                "markdown", "markdown_inline", "asm", "nasm", "doxygen",
        }
        local absent = {}
        for _, lang in ipairs( langs ) do
                if #vim.api.nvim_get_runtime_file( "parser/" .. lang .. ".so", false ) == 0 then
                        absent[#absent + 1] = lang
                end
        end
        if #absent == 0 then
                h.ok( "全部 " .. #langs .. " 个 parser 已安装" )
        else
                h.warn( "未安装: " .. table.concat( absent, ", " ) .. "（:TSInstall 逐个装）" )
        end

        ---- 5. 主题 ------------------------------------------------------------------------------
        h.start( "主题" )
        h.info( "当前: " .. tostring( vim.g.colors_name ) )
        h.info( "切换: :Toku / :One / :Sing  查看: :Theme" )

        ---- 5.5 补全 ----------------------------------------------------------------------------
        h.start( "补全（blink.cmp）" )
        local ok_blink = pcall( require, "blink.cmp" )
        if not ok_blink then
                h.warn( "blink.cmp 未安装" )
        else
                local impl = ( require( "blink.cmp.config" ).fuzzy or {} ).implementation
                h.info( "fuzzy.implementation = " .. tostring( impl ) )
                pcall( require, "blink.cmp.fuzzy" )
                if package.loaded["blink_cmp_fuzzy"] ~= nil then
                        h.ok( "模糊匹配：Rust 实现已加载" )
                else
                        h.warn( "模糊匹配：回退 Lua 实现（够用；想换 Rust 版：cd blink.cmp 目录后 cargo build --release）" )
                end
                h.info( "补全入口只有 <C-CR>；正常打字不触发；<C-space> 留给输入法" )
        end

        ---- 6. 外部工具 --------------------------------------------------------------------------
        h.start( "环境" )
        if executables() then h.ok( "nvim 可执行" ) end
        h.info( "插件管理: :Syu（vim.pack.update）" )
        h.info( "冒烟测试: scripts/smoke.sh" )
end

return M
