-- 状态栏配色取自 Obsidian 调色板（theme/obsidian.lua 的 C 表），与 kitty 主题同步
local C = require( "theme.obsidian" ).colors

require( 'lualine' ).setup(
        {
                options =
                {
                        theme = {
                                normal = {
                                        a = { fg = C.black, bg = C.accent, gui = 'bold' },
                                        b = { fg = C.fg, bg = C.bg_highlight },
                                        c = { fg = C.fg, bg = C.bg_statusline },
                                },
                                insert   = { a = { fg = C.black, bg = C.green, gui = 'bold' } },
                                visual   = { a = { fg = C.black, bg = C.magenta, gui = 'bold' } },
                                replace  = { a = { fg = C.black, bg = C.red, gui = 'bold' } },
                                command  = { a = { fg = C.black, bg = C.yellow, gui = 'bold' } },
                                terminal = { a = { fg = C.black, bg = C.cyan, gui = 'bold' } },
                                inactive = {
                                        a = { fg = C.fg_gutter, bg = C.bg, gui = 'bold' },
                                        b = { fg = C.fg_gutter, bg = C.bg },
                                        c = { fg = C.fg_gutter, bg = C.bg_statusline },
                                },
                        },
                        component_separators = { left = '|', right = '|' },
                        section_separators = { left = '', right = '' },
                },
                sections =
                {
                        lualine_a = { 'mode' },
                        lualine_b = { 'branch', 'diff', 'diagnostics' },
                        lualine_c = { { 'filename', path=3 } },
                        lualine_x = { 'encoding', 'fileformat', 'filetype', 'ctime' },
                        lualine_y = { 'progress' },
                        lualine_z = { 'location' }
                },
        }
)
