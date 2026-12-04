-- 冒烟测试断言：由 scripts/smoke.sh 在隔离的 XDG 环境中调用。
-- 只读配置、不改文件；任何 FAIL 都会让 nvim 以非 0 退出。

local fails = {}

local function ok( cond, name, detail )
        if cond then
                io.write( string.format( "  ✓ %s\n", name ) )
        else
                fails[#fails + 1] = name .. ( detail and ( "  (" .. tostring( detail ) .. ")" ) or "" )
                io.write( string.format( "  ✗ %s%s\n", name, detail and ( "  (" .. tostring( detail ) .. ")" ) or "" ) )
        end
end

local function section( title )
        io.write( "\n" .. title .. "\n" )
end

-- ── 1. 外部命令都已注册 ─────────────────────────────────────────────────────
section( "外部命令" )
for _, name in ipairs( {
        "Oil", "Neotree", "AerialToggle", "Telescope",
        "RunCode", "RunFile", "RunProject", "RunClose",
        "Syu", "Toku", "One", "Sing", "Theme",
} ) do
        ok( vim.fn.exists( ":" .. name ) == 2, ":" .. name )
end

-- ── 2. 关键键位都已定义 ─────────────────────────────────────────────────────
section( "键位" )
local leader = vim.g.mapleader or "\\"
for _, spec in ipairs( {
        { "n", leader .. "ff", "文件搜索" },
        { "n", leader .. "e",  "文件树" },
        { "n", leader .. "w",  "保存" },
        { "n", "-",            "Oil" },
        { "n", "<leader>swh",  "窗口交换" },
} ) do
        local lhs = spec[2]
        local got = vim.fn.maparg( lhs, spec[1] )
        ok( got ~= "", spec[3] .. " " .. lhs )
end

-- ── 3. 不再有自定义 _G 全局（模块化改造的验收点）────────────────────────────
section( "无 _G 全局" )
for _, g in ipairs( { "toggle_qf", "comment_line", "pad_brackets" } ) do
        ok( _G[g] == nil, "_G." .. g .. " 已移除" )
end

-- ── 4. 主题 ─────────────────────────────────────────────────────────────────
section( "主题" )
ok( vim.g.colors_name == "singularity", "默认主题 = singularity", vim.g.colors_name )
local cursor = vim.api.nvim_get_hl( 0, { name = "Cursor" } )
ok( cursor.bg ~= nil or cursor.fg ~= nil, "Cursor 高亮已设置" )

-- ── 5. LSP：配置已注册且已启用 ──────────────────────────────────────────────
section( "LSP" )
local expected = {
        "clangd", "rust_analyzer", "omnisharp", "jdtls",
        "lua_ls", "pyright", "intelephense", "ts_ls",
        "bashls", "html", "cssls", "jsonls", "yamlls", "lemminx",
        "marksman", "taplo", "dosini_ls", "sqlls", "vimls",
}
local missing_cfg, missing_enable = {}, {}
for _, name in ipairs( expected ) do
        local cfg = vim.lsp.config[name]
        if not cfg or not cfg.cmd then missing_cfg[#missing_cfg + 1] = name end
        local enabled = false
        if vim.lsp.is_enabled then
                enabled = vim.lsp.is_enabled( name )
        end
        if not enabled then missing_enable[#missing_enable + 1] = name end
end
ok( #missing_cfg == 0, "服务器配置齐全（" .. #expected .. " 个）", table.concat( missing_cfg, "," ) )
ok( #missing_enable == 0, "服务器全部 enable", table.concat( missing_enable, "," ) )

-- lua_ls 必须能看到插件库（时序 Bug 的验收点）：library 由 before_init 在启动服务器前现算，
-- 这里手动触发一次 before_init，验证算出来的条目覆盖了插件目录。
local lcfg = vim.lsp.config.lua_ls
local lib
if type( lcfg ) == "table" and type( lcfg.before_init ) == "function" then
        pcall( lcfg.before_init, {}, lcfg )
        lib = lcfg.settings and lcfg.settings.Lua
                and lcfg.settings.Lua.workspace and lcfg.settings.Lua.workspace.library
end
ok( type( lib ) == "table" and #lib > 20, "lua_ls workspace.library 覆盖插件目录", lib and #lib or 0 )

-- ── 6. treesitter parser 在盘 ───────────────────────────────────────────────
section( "Treesitter" )
local parsers = vim.api.nvim_get_runtime_file( "parser/lua.so", false )
ok( #parsers > 0, "lua parser 已安装" )

-- ── 7. 插件已进入 rtp ───────────────────────────────────────────────────────
section( "插件 rtp" )
-- octo 是懒加载（packages.lua 里 load = false），启动时不在 rtp，只验证入口命令存在
ok( vim.fn.exists( ":Gh" ) == 2, "octo 懒加载入口 :Gh 已注册" )
local function on_rtp( pat )
        return #vim.api.nvim_get_runtime_file( "lua/" .. pat, false ) > 0
end
for _, spec in ipairs( {
        { "image", "image.nvim" }, { "notify", "nvim-notify" },
        { "dressing", "dressing.nvim" }, { "gitsigns", "gitsigns.nvim" },
        { "oil", "oil.nvim" },
        { "telescope", "telescope.nvim" }, { "neo-tree", "neo-tree.nvim" },
        { "lualine", "lualine.nvim" }, { "markview", "markview.nvim" },
} ) do
        ok( on_rtp( spec[1] ), spec[2] )
end

-- ── 7.5 文件类型局部设置 ───────────────────────────────────────────────────
-- 这张表就是「缩进应该是什么」的唯一声明：加语言时在这里加一行，跑 smoke 就知道有没有漏配文件。
-- 8 是 lua/config/options.lua 的全局默认，其余值必须有明确来源：
--   要么本仓库 after/ftplugin/<ft>.lua，要么 nvim 自带 ftplugin（列在 FROM_RUNTIME 里）。
section( "Filetype 局部设置" )

local EXPECT_INDENT = {
        ---- 你偏好的 8 空格（全局默认，无需文件）----------------------------------------
        c = 8, cpp = 8, asm = 8, nasm = 8, sh = 8,
        ---- 本仓库 after/ftplugin/ 显式声明 -------------------------------------------------
        python = 4, java = 4, cs = 4, php = 4, sql = 4, qml = 4, toml = 4,
        html = 3,
        lua = 2, javascript = 2, typescript = 2, css = 2, json = 2, xml = 2, vim = 2,
        ---- 由 nvim 自带 ftplugin 提供 -----------------------------------------------------
        rust = 4, markdown = 4, yaml = 2,
}
local FROM_RUNTIME = { rust = true, markdown = true, yaml = true }

local function ft_probe( ft )
        vim.cmd( "enew" )
        vim.bo.filetype = ft
        return { sw = vim.bo.shiftwidth, wrap = vim.wo.wrap }
end

local bad = {}
for ft, want in pairs( EXPECT_INDENT ) do
        local got = ft_probe( ft ).sw
        if got ~= want then
                bad[#bad + 1] = string.format( "%s=%d(应为%d)", ft, got, want )
        end
end
table.sort( bad )
ok( #bad == 0, "缩进符合期望（" .. vim.tbl_count( EXPECT_INDENT ) .. " 种语言）", table.concat( bad, " " ) )

-- 非全局默认的缩进，必须有明确来源，不能是「碰巧」
local cfg_root = vim.fn.stdpath( "config" )
local no_source = {}
for ft, want in pairs( EXPECT_INDENT ) do
        if want ~= 8 and not FROM_RUNTIME[ft] then
                if vim.uv.fs_stat( cfg_root .. "/after/ftplugin/" .. ft .. ".lua" ) == nil then
                        no_source[#no_source + 1] = ft
                end
        end
end
table.sort( no_source )
ok( #no_source == 0, "非默认缩进都有 after/ftplugin 声明", table.concat( no_source, "," ) )

local md = ft_probe( "markdown" )
ok( md.wrap == true, "markdown wrap=true", md.wrap )
vim.cmd( "enew!" )

-- ── 8. 只启用名单里的服务器 ────────────────────────────────────────────────
-- 装了 nvim-lspconfig 后 rtp 上有 400+ 份 lsp/*.lua；必须确认没有把它们全部启用。
section( "LSP 启用范围" )
local config_root = vim.fs.normalize( vim.fn.stdpath( "config" ) )
local mine = {}
for _, f in ipairs( vim.api.nvim_get_runtime_file( "lsp/*.lua", true ) ) do
        if vim.fs.normalize( f ):sub( 1, #config_root + 1 ) == config_root .. "/" then
                mine[#mine + 1] = vim.fn.fnamemodify( f, ":t:r" )
        end
end
ok( #mine <= 5, "本仓库的 lsp 定制文件（lsp/ + after/lsp/）只有少数几份", #mine )

local off = {}
for _, name in ipairs( { "ada_ls", "agda_ls", "gopls", "zls", "dockerls" } ) do
        local on = false
        if vim.lsp.is_enabled then on = vim.lsp.is_enabled( name ) end
        if on then off[#off + 1] = name end
end
ok( #off == 0, "未误启用 lspconfig 的其它配置", table.concat( off, "," ) )

-- 定制确实来自 after/lsp/
local lua_ls_cfg = vim.lsp.config.lua_ls
ok( lua_ls_cfg ~= nil and type( lua_ls_cfg.filetypes ) == "table",
        "lua_ls 仍持有 lspconfig 的 filetypes", lua_ls_cfg and vim.inspect( lua_ls_cfg.filetypes ) )
ok( type( lua_ls_cfg.before_init ) == "function", "lua_ls.before_init 来自 after/lsp/" )
local bashls_cfg = vim.lsp.config.bashls
ok( bashls_cfg ~= nil and vim.tbl_contains( bashls_cfg.filetypes or {}, "zsh" ),
        "bashls filetypes 含 zsh（after/lsp 覆盖生效）", bashls_cfg and vim.inspect( bashls_cfg.filetypes ) )
ok( ( vim.lsp.config.dosini_ls or {} ).cmd ~= nil, "dosini_ls 来自本仓库 lsp/" )

-- ── 9. checkhealth 可运行 ───────────────────────────────────────────────────
section( "健康检查" )
local ok_health = pcall( vim.cmd, "checkhealth user" )
ok( ok_health, ":checkhealth user 可运行" )

-- ── 9.5 Mason 与服务器清单的一致性 ────────────────────────────────────────
-- lua/lsp/init.lua 是唯一事实来源：SERVERS 必须正好等于 MASON ∪ SYSTEM，且两组不重叠。
section( "Mason 与服务器清单" )
local lsp_mod = require( "lsp" )
local mason_list = lsp_mod.mason or {}
local system_list = lsp_mod.system or {}
local servers_list = lsp_mod.servers or {}

local local_list = lsp_mod.local_servers or {}
ok( #mason_list > 0, "导出了 mason 名单", #mason_list )
ok( #servers_list == #mason_list + #local_list + #system_list,
        "SERVERS = MASON ∪ LOCAL ∪ SYSTEM（无遗漏）",
        #servers_list .. " vs " .. ( #mason_list + #local_list + #system_list ) )

local seen, dup = {}, {}
for _, n in ipairs( mason_list ) do seen[n] = "mason" end
for _, n in ipairs( local_list ) do
        if seen[n] then dup[#dup + 1] = n end
        seen[n] = "local"
end
for _, n in ipairs( system_list ) do
        if seen[n] then dup[#dup + 1] = n end
        seen[n] = "system"
end
ok( #dup == 0, "三组之间不重叠", table.concat( dup, "," ) )

-- mason-lspconfig 只认 lspconfig 收录的名字：LOCAL 组绝不能出现在 mason 名单里，
-- 否则每次启动都会弹 "is not a valid entry in ensure_installed"
local leaked = {}
for _, n in ipairs( local_list ) do
        if vim.tbl_contains( mason_list, n ) then leaked[#leaked + 1] = n end
end
ok( #leaked == 0, "LOCAL 组没有混进 mason 名单", table.concat( leaked, "," ) )

ok( vim.tbl_contains( system_list, "clangd" ), "clangd 归 SYSTEM（不与 mason 抢 PATH）" )

local mason_bin = vim.fn.stdpath( "data" ) .. "/mason/bin"
ok( ( vim.env.PATH or "" ):find( mason_bin, 1, true ) ~= nil, "mason/bin 已在 PATH" )

-- ── 9.6 补全行为契约（blink.cmp）─────────────────────────────────────────
-- 契约：正常打字绝不自动弹；只有 <C-CR> 一个入口。这里锁住配置与键位，防止以后被改回去。
section( "补全契约" )
local ok_bcfg, bcfg = pcall( require, "blink.cmp.config" )
ok( ok_bcfg, "blink.cmp 已加载" )
if ok_bcfg then
        local trig = bcfg.completion.trigger
        local auto = {}
        for _, key in ipairs( {
                "show_on_keyword", "show_on_trigger_character",
                "show_on_insert_on_trigger_character", "show_on_accept_on_trigger_character",
                "show_on_backspace", "show_on_backspace_in_keyword",
        } ) do
                if trig[key] == true then auto[#auto + 1] = key end
        end
        ok( #auto == 0, "没有任何自动触发开启", table.concat( auto, "," ) )

        -- menu.auto_show 被 blink 包成函数，取值时要调用
        local auto_show = bcfg.completion.menu.auto_show
        if type( auto_show ) == "function" then auto_show = auto_show( {} ) end
        ok( auto_show ~= true, "菜单不会自动出现", tostring( auto_show ) )

        -- <C-space> 是输入法切换键：blink 的 preset 会绑 { show, show_documentation,
        -- hide_documentation } 且**没有 fallback**，不摘掉就会"切输入法的同时弹菜单"
        ok( bcfg.keymap["<C-space>"] == false, "blink 未占用 <C-space>（输入法切换键）",
                vim.inspect( bcfg.keymap["<C-space>"] ) )
end

local cspace_bound = false
for _, m in ipairs( vim.api.nvim_get_keymap( "i" ) ) do
        if m.lhs == "<C-space>" then cspace_bound = true end
end
ok( not cspace_bound, "insert 模式下没有 <C-space> 映射" )

local cc_map
for _, m in ipairs( vim.api.nvim_get_keymap( "i" ) ) do
        if m.lhs == "<C-CR>" then cc_map = m end
end
ok( cc_map ~= nil, "insert <C-CR> 映射存在" )
ok( cc_map ~= nil and cc_map.callback ~= nil, "它是函数映射（走 blink API）" )
ok( vim.fn.maparg( "<C-.>", "i" ) == "", "<C-.> 已移除" )

-- <C-CR> 必须与 <CR> 是不同的键序列，否则按回车会误触发补全
ok( vim.keycode( "<C-CR>" ) ~= vim.keycode( "<CR>" ),
        "<C-CR> 与 <CR> 可区分（终端需支持 kitty 键盘协议）",
        vim.inspect( vim.keycode( "<C-CR>" ) ) )

-- ── 10. 模块加载完整性 ─────────────────────────────────────────────────────
-- 约定：目录里的每个文件都必须真的跑起来了。配置文件写错语法时，加载器会 pcall 兜住并 notify，
-- 但不进 package.loaded —— 这里就是抓这种情况。
section( "模块加载完整性" )
local function stems( pattern )
        local list = {}
        for _, f in ipairs( vim.api.nvim_get_runtime_file( pattern, true ) ) do
                if f:sub( 1, #cfg_root + 1 ) == cfg_root .. "/" then
                        list[#list + 1] = vim.fn.fnamemodify( f, ":t:r" )
                end
        end
        table.sort( list )
        return list
end

local unloaded = {}
for _, name in ipairs( stems( "lua/plugins/config/*.lua" ) ) do
        if package.loaded["plugins.config." .. name] == nil then
                unloaded[#unloaded + 1] = "plugins.config." .. name
        end
end
for _, name in ipairs( stems( "lua/config/keymaps/*.lua" ) ) do
        if name ~= "init" and package.loaded["config.keymaps." .. name] == nil then
                unloaded[#unloaded + 1] = "config.keymaps." .. name
        end
end
for _, name in ipairs( stems( "lua/config/autocmds/*.lua" ) ) do
        if name ~= "init" and package.loaded["config.autocmds." .. name] == nil then
                unloaded[#unloaded + 1] = "config.autocmds." .. name
        end
end
ok( #unloaded == 0, "所有配置模块都成功加载", table.concat( unloaded, "," ) )

-- ── 11. 清单一致性：lock 里不该有 packages.lua 没声明的插件 ────────────────
-- 「删插件」最容易漏的一步：packages.lua 删了，lock 还留着。
section( "清单一致性" )
local pk_src = table.concat( vim.fn.readfile( cfg_root .. "/lua/packages.lua" ), "\n" )
local declared = {}
for repo in pk_src:gmatch( "github%.com/[%w%-_%.]+/([%w%-_%.]+)" ) do
        local name = repo:gsub( "%.git$", "" )
        declared[name] = true
        declared[( name:gsub( "%.nvim$", "" ) )] = true
end

local ok_lock, lock = pcall( function()
        return vim.json.decode( table.concat( vim.fn.readfile( cfg_root .. "/nvim-pack-lock.json" ), "\n" ) )
end )
-- 明确保留的插件：目录留在 pack/opt 里备用，但不在 packages.lua 声明、不进 rtp、不占启动时间。
-- 这里列出来是为了让断言仍然能发现「新出现的、非预期的残留」。
local ARCHIVED = {
        "alpha-nvim", "bufswi.nvim", "jieba.nvim", "mdmath.nvim", "mini.comment",
        "nabla.nvim", "render-markdown.nvim", "snacks.nvim", "texmath.nvim",
        "vim-tmux-navigator",
}
local archived = {}
for _, name in ipairs( ARCHIVED ) do
        archived[name] = true
end

local stale = {}
if ok_lock and type( lock ) == "table" and lock.plugins then
        for name in pairs( lock.plugins ) do
                local base = name:gsub( "%.nvim$", "" )
                if not declared[name] and not declared[base] and not archived[name] and not archived[base] then
                        stale[#stale + 1] = name
                end
        end
end
table.sort( stale )
ok( ok_lock and #stale == 0, "lock 里没有未声明的插件（残留，白名单见 ARCHIVED）", table.concat( stale, "," ) )

-- ── 12. 内部引用完整性：require 的目标必须存在 ─────────────────────────────
-- 「删/改模块」最容易漏的一步：键位里还 require 着已经不存在的 util/theme 模块。
section( "内部引用完整性" )
local function module_exists( mod )
        local path = mod:gsub( "%.", "/" )
        return #vim.api.nvim_get_runtime_file( "lua/" .. path .. ".lua", false ) > 0
                or #vim.api.nvim_get_runtime_file( "lua/" .. path .. "/init.lua", false ) > 0
end

local PREFIX = { "util.", "theme.", "config.", "plugins.config.", "lsp." }
local seen, broken = {}, {}
local function scan( dir )
        local fd = vim.uv.fs_scandir( dir )
        if not fd then return end
        while true do
                local name, kind = vim.uv.fs_scandir_next( fd )
                if not name then break end
                local full = dir .. "/" .. name
                if kind == "directory" then
                        scan( full )
                elseif name:match( "%.lua$" ) then
                        local src = table.concat( vim.fn.readfile( full ), "\n" )
                        for mod in src:gmatch( "require%s*%(?%s*[\"']([%w%._%-]+)[\"']" ) do
                                for _, p in ipairs( PREFIX ) do
                                        if mod:sub( 1, #p ) == p and not seen[mod] then
                                                seen[mod] = true
                                                if not module_exists( mod ) then
                                                        broken[#broken + 1] = mod
                                                end
                                        end
                                end
                        end
                end
        end
end
scan( cfg_root .. "/lua" )
scan( cfg_root .. "/after" )
table.sort( broken )
ok( #broken == 0, "配置里的 require 目标都存在", table.concat( broken, "," ) )

-- ── 汇总 ────────────────────────────────────────────────────────────────────
io.write( "\n" )
if #fails == 0 then
        io.write( "全部断言通过\n" )
        vim.cmd( "qa!" )
else
        io.write( string.format( "%d 项失败:\n", #fails ) )
        for _, f in ipairs( fails ) do io.write( "  - " .. f .. "\n" ) end
        vim.cmd( "cquit 1" )
end
