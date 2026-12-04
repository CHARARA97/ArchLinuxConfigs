---- 依赖清单 -------------------------------------------------------------------------------------
---- 全仓唯一的插件列表。只做声明，不做 setup；各插件怎么配见 lua/plugins/config/ 下的同名文件 ----
---- 增删插件只改这里；改某个插件的配置只改 plugins/config/ 下那一个文件 -------------------------
vim.pack.add(
        {
                ---- 依赖（被其他插件间接使用，也显式列出便于阅读）--------------------------------
                "https://github.com/nvim-lua/plenary.nvim.git",
                "https://github.com/MunifTanjim/nui.nvim",
                "https://github.com/nvim-tree/nvim-web-devicons.git",

                ---- LSP -----------------------------------------------------------------------------
                ---- lspconfig：纯数据包，几百个服务器的 cmd / filetypes / root_markers 默认值 ----------
                "https://github.com/neovim/nvim-lspconfig.git",
                ---- mason：服务器安装器；mason-lspconfig：名字映射 + 按名单批量安装 --------------------
                "https://github.com/mason-org/mason.nvim.git",
                "https://github.com/mason-org/mason-lspconfig.nvim.git",

                ---- 文件浏览 / 搜索 -----------------------------------------------------------------
                "https://github.com/nvim-neo-tree/neo-tree.nvim.git",
                "https://github.com/stevearc/oil.nvim.git",
                "https://github.com/nvim-telescope/telescope.nvim.git",

                ---- 界面 ---------------------------------------------------------------------------
                ---- blink.indent：缩进竖线（只要静态线，见 config/blink_indent.lua）
                "https://github.com/saghen/blink.indent.git",

                ---- pretty_hover：重排 LSP hover 内容（K 的窗口）
                "https://github.com/Fildo7525/pretty_hover.git",
                "https://github.com/nvim-lualine/lualine.nvim",
                "https://github.com/archibate/lualine-time",
                "https://github.com/stevearc/aerial.nvim",
                "https://github.com/mrjones2014/smart-splits.nvim",

                ---- 主题 ---------------------------------------------------------------------------
                "https://github.com/folke/tokyonight.nvim.git",
                "https://github.com/navarasu/onedark.nvim.git",

                ---- 补全 ---------------------------------------------------------------------------
                ---- 锁 v1：main 是 v2，仍在 breaking changes，且还要额外的 blink.lib -----------------
                { src = "https://github.com/Saghen/blink.cmp.git", version = "v1" },

                ---- 语法 / 编辑 ---------------------------------------------------------------------
                "https://github.com/nvim-treesitter/nvim-treesitter",
                "https://github.com/norcalli/nvim-colorizer.lua.git",

                ---- 运行 / 终端 ---------------------------------------------------------------------
                "https://github.com/akinsho/toggleterm.nvim",
                "https://github.com/CRAG666/code_runner.nvim.git",

                ---- 语言专项 -----------------------------------------------------------------------
                "https://github.com/Julian/lean.nvim",

                ---- 输入法 -------------------------------------------------------------------------
                "https://github.com/keaising/im-select.nvim",

                ---- Markdown 生态 ------------------------------------------------------------------
                "https://github.com/obsidian-nvim/obsidian.nvim",
                "https://github.com/OXY2DEV/markview.nvim",

                ---- 杂项 ---------------------------------------------------------------------------
                ---- 原 snacks.nvim 拆成这 5 个独立插件（bigfile/quickfile 改为自写 autocmd）------
                "https://github.com/3rd/image.nvim.git",
                "https://github.com/rcarriga/nvim-notify.git",
                "https://github.com/stevearc/dressing.nvim.git",
                "https://github.com/lewis6991/gitsigns.nvim.git",
                ---- octo 启动要 22ms（要拉起 telescope 集成），改成懒加载：首次 :Gh 时才 packadd --
                { src = "https://github.com/pwntester/octo.nvim.git", load = false },
        }
)
