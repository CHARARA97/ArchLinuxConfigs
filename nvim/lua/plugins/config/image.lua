---- image.nvim：在 buffer 里内联渲染图片 ----------------------------------------------------------
---- 替代 snacks.image。前提：终端支持 Kitty 图形协议（kitty / ghostty / WezTerm）+ 装了 ImageMagick。
---- 处理器用默认的 magick_cli（调 `magick` 命令），不需要 luarocks。

local ok, image = pcall( require, "image" )
if not ok then
        vim.notify( "[plugins] image.nvim 未安装，运行 :Syu 下载", vim.log.levels.WARN )
        return
end

image.setup( {
        backend   = "kitty",
        processor = "magick_cli",

        integrations = {
                ---- Markdown 里的图片内联显示（原 snacks.image.doc 的行为）--------------------
                markdown = {
                        enabled                  = true,
                        clear_in_insert_mode     = false,
                        download_remote_images   = true,
                        only_render_image_at_cursor = false,
                        floating_windows         = false,
                        filetypes                = { "markdown", "vimwiki" },
                },
                html = { enabled = true },
                neorg = { enabled = false },
                typst = { enabled = false },
                css   = { enabled = false },
        },

        ---- 单张图片的显示上限；百分比是相对窗口大小 --------------------------------------------
        max_width  = nil,
        max_height = nil,
        max_width_window_percentage  = nil,
        max_height_window_percentage = 50,

        ---- 窗口重叠时清掉图片，避免遮挡 --------------------------------------------------------
        window_overlap_clear_enabled = true,
        window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },

        ---- 直接打开图片文件时就渲染 ------------------------------------------------------------
        hijack_file_patterns = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp", "*.avif" },
} )
