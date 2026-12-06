-- 全局选项。任何插件的 setup 之前执行，所以这里不要 require 插件。

local opt = vim.opt
local cmd = vim.cmd

-- Leader：必须最先设，之后插件里的 <leader> 才拿得到正确前缀
vim.g.mapleader      = ' '
vim.g.maplocalleader = ' '

opt.termguicolors = true    -- 24-bit 真彩色，所有 gui* 颜色的前提

-- 行号与标记栏
opt.number         = true
opt.relativenumber = true   -- 相对行号，配合 j/k 与计数跳转
opt.signcolumn     = "yes"

-- 缩进：默认 8 空格。各语言的覆盖在 after/ftplugin/，不要在别处改
opt.tabstop     = 8
opt.shiftwidth  = 8
opt.expandtab   = true      -- Tab 转空格
opt.autoindent  = true      -- 新行继承上一行缩进
opt.shiftround  = true      -- 缩进对齐到 shiftwidth 的整数倍
cmd( "filetype plugin indent on" )

-- 换行与列宽
opt.wrap        = false     -- 需要软换行的文件类型见 config/autocmds/wrap.lua
opt.colorcolumn = "80,100"

-- 搜索
opt.ignorecase = true
opt.smartcase  = true       -- 输入含大写时自动区分大小写

-- 编辑
opt.clipboard   = "unnamedplus"   -- 与系统剪贴板共享
opt.conceallevel = 2
opt.cursorline   = true
opt.cursorcolumn = true
opt.scrolloff    = 8              -- 光标上下至少留 8 行
opt.undofile     = true           -- 撤销历史持久化
opt.startofline  = false          -- 粘贴后不把光标移到行首

-- 分屏
opt.splitright = true
opt.splitbelow = true

-- 补全菜单：手动触发时直接插入首个候选
-- 自动弹出已关（见 lsp/init.lua 与 blink 配置）；想只显示不插入，改成 menu,menuone,noinsert,noselect,popup
opt.completeopt = "menu,menuone,popup"

-- 折叠：用 #region / #endregion 标记（C++ 写 // #region 名字，Lua 写 -- #region）
-- 换 Vim 传统标记：opt.foldmarker = "{{{,}}}"，支持 {{{1 / {{{2 分级
-- MSVC 的 #pragma region 含空格，必须转义："#pragma\\ region,#pragma\\ endregion"
opt.foldmethod  = "marker"
opt.foldmarker  = "#region,#endregion"
opt.foldenable  = true
opt.foldlevel   = 99        -- 新文件默认全展开，已打开的由 view.lua 恢复
opt.foldcolumn  = "1"       -- 左边缘折叠列，设 "0" 关闭
opt.foldminlines = 1        -- 允许折叠只有一行的块

-- 折叠行的填充字符：nvim 0.11+ 默认是圆点 ·，这里换成空格
vim.opt.fillchars:append({ fold = " " })

-- 禁用用不到的语言 Provider，避免 :checkhealth 报警告
vim.g.loaded_node_provider    = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_perl_provider    = 0
vim.g.loaded_ruby_provider    = 0
