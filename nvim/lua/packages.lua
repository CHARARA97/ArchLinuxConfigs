-- 依赖清单：全仓唯一的插件列表。只做声明，不做 setup。
-- 增删插件改这里；某个插件怎么配见 plugins/config/ 下同名文件。
--
-- 懒加载的例外（lean / obsidian）不在这里声明，见 plugins/lazy.lua 的说明。

vim.pack.add( {
        -- 依赖（被其他插件间接使用，显式列出便于阅读）
        "https://github.com/nvim-lua/plenary.nvim.git",
        "https://github.com/MunifTanjim/nui.nvim",
        "https://github.com/nvim-tree/nvim-web-devicons.git",

        -- LSP
        -- lspconfig 是纯数据包，提供几百个服务器的 cmd / filetypes / root_markers 默认值
        -- mason 装服务器，mason-lspconfig 做名字映射与按名单批量安装
        "https://github.com/neovim/nvim-lspconfig.git",
        "https://github.com/mason-org/mason.nvim.git",
        "https://github.com/mason-org/mason-lspconfig.nvim.git",

        -- 文件浏览 / 搜索
        "https://github.com/nvim-neo-tree/neo-tree.nvim.git",
        "https://github.com/stevearc/oil.nvim.git",
        "https://github.com/nvim-telescope/telescope.nvim.git",

        -- 界面
        -- 主题：Obsidian 由 lua/theme/obsidian.lua 独立定义，不依赖第三方配色插件
        -- vim-wordmotion：w/e/b/ge/iw/aw 按驼峰与下划线切分（配置见 config/preload.lua 的 g: 变量）
        "https://github.com/chaoren/vim-wordmotion.git",
        -- blink.indent：缩进竖线，只用静态线（配置见 config/blink_indent.lua）
        "https://github.com/saghen/blink.indent.git",
        -- pretty_hover：重排 LSP hover 内容（K 的窗口）
        "https://github.com/Fildo7525/pretty_hover.git",
        "https://github.com/nvim-lualine/lualine.nvim",
        "https://github.com/archibate/lualine-time",
        "https://github.com/stevearc/aerial.nvim",

        -- 补全
        -- 锁 v1：main 是 v2，仍在 breaking changes，且要额外的 blink.lib
        { src = "https://github.com/Saghen/blink.cmp.git", version = "v1" },

        -- 语法 / 编辑
        "https://github.com/nvim-treesitter/nvim-treesitter",
        "https://github.com/norcalli/nvim-colorizer.lua.git",

        -- 运行 / 终端
        "https://github.com/akinsho/toggleterm.nvim",
        "https://github.com/CRAG666/code_runner.nvim.git",

        -- 输入法
        "https://github.com/keaising/im-select.nvim",

        -- Markdown
        -- markview 已停用：它带 plugin/markview.lua 会自动 setup 默认配置，
        -- 光注释掉 config 里的 setup 不生效。要恢复就取消下面这行注释，
        -- 并去掉 plugins/config/markview.lua 里的注释。
        -- "https://github.com/OXY2DEV/markview.nvim",

        -- 杂项
        "https://github.com/3rd/image.nvim.git",
        "https://github.com/rcarriga/nvim-notify.git",
        "https://github.com/stevearc/dressing.nvim.git",
        "https://github.com/lewis6991/gitsigns.nvim.git",
        -- octo：没有 plugin/ 目录，所以 packadd 只加 runtimepath、不 source 任何东西，
        --       启动零开销。真正的加载发生在首次 :Gh 时（require("octo")，约 22ms）
        "https://github.com/pwntester/octo.nvim.git",
} )
