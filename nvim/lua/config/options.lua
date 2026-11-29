local opt = vim.opt
local cmd = vim.cmd

---- Leader 键：必须最先设置，之后任何插件配置里的 <leader> 才拿得到正确前缀 -----------------------
vim.g.mapleader      = ' '
vim.g.maplocalleader = ' '

opt.termguicolors = true                ---- 24-bit 真彩色：所有 :hi gui* 颜色的前提 --------

opt.number = true                       ---- 显示行号 ----------------------------------------------
opt.relativenumber = true               ---- 显示相对行号（方便跳转） ------------------------------
opt.signcolumn = "yes"                  ---- 显示标记栏 --------------------------------------------

opt.tabstop = 8                         ---- Tab键显示为8个空格宽度 --------------------------------
opt.shiftwidth = 8                      ---- 自动缩进时为8个空格 -----------------------------------
opt.expandtab = true                    ---- 将Tab转换为空格 ---------------------------------------
opt.autoindent = true                   ---- 继承基础缩进 ------------------------------------------
opt.shiftround = true                   ---- 缩进自动对齐 ------------------------------------------
cmd( "filetype plugin indent on" )      ---- 自动决定缩进方式 --------------------------------------

opt.wrap = false                        ---- 禁用软换行 --------------------------------------------
opt.colorcolumn = "80,100"              ---- 列宽提示线 --------------------------------------------

opt.ignorecase = true                   ---- 搜索时忽略大小写 --------------------------------------
opt.smartcase = true                    ---- 如果搜索包含大写，则开启大小写敏感 --------------------

-- opt.mouse = 'a'                      ---- 启用鼠标支持 ------------------------------------------
opt.clipboard = "unnamedplus"           ---- 与系统共享剪切板 --------------------------------------

opt.conceallevel = 2

opt.cursorline = true                   ---- 高亮当前行 --------------------------------------------
opt.cursorcolumn = true                 ---- 高亮当前列 --------------------------------------------

opt.scrolloff = 8                       ---- 光标上下最少保留八行 ----------------------------------

opt.undofile = true                     ---- 保存撤销历史 ------------------------------------------

opt.startofline = false                 ---- 粘贴时不再将光标移到行首 ------------------------------

opt.splitright = true                   ---- 分窗时分到右侧 ----------------------------------------
opt.splitbelow = true                   ---- 分窗时分到下面 ----------------------------------------

---- 补全行为：手动触发时直接插入首个候选（自动弹出已由 lsp/init.lua 的 autotrigger=false 关掉）--
---- 需要「只显示菜单、不插入任何文字」时，改成 menu,menuone,noinsert,noselect,popup ------------
opt.completeopt = "menu,menuone,popup"

---- 代码折叠：按注释标记折（C++ 写 // #region 名字 … // #endregion，Lua 写 -- #region）--------
---- 换 Vim 传统标记：opt.foldmarker = "{{{,}}}"（支持 {{{1 / {{{2 分级嵌套）--------------------
---- 想用 MSVC 风格：#pragma region 里有空格，必须转义成 "#pragma\\ region,#pragma\\ endregion" ----
opt.foldmethod = "marker"               ---- 按标记折叠 ---------------------------------------------
opt.foldmarker = "#region,#endregion"   ---- 折叠起始 / 结束标记 ------------------------------------
opt.foldenable = true                   ---- 启用折叠 -----------------------------------------------
opt.foldlevel = 99                      ---- 新打开的文件默认全展开（已有视图由 loadview 恢复）----
opt.foldcolumn = "1"                    ---- 左侧折叠列（0 可关闭）----------------------------------
opt.foldminlines = 1                    ---- 只有一行的折叠也允许关闭 ---------------------------------
---- opt.encoding = "UTF-8" ------------------------------------------------------------------------
---- opt.fileencoding = "UTF-8" --------------------------------------------------------------------
---- opt.fileencodings = "ucs-bom,utf-8,gbk,gb2312,cp936,latin1" -----------------------------------

---- 禁用不需要的语言 Provider，以清理 :checkhealth 警告 -------------------------------------------
vim.g.loaded_node_provider = 0          ---- 禁用 Node.js Provider ---------------------------------
vim.g.loaded_python3_provider = 0       ---- 禁用 Python3 Provider ---------------------------------
vim.g.loaded_perl_provider = 0          ---- 禁用 Perl Provider ------------------------------------
vim.g.loaded_ruby_provider = 0          ---- 禁用 Ruby Provider ------------------------------------
