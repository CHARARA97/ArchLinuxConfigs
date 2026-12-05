-- 加载核心配置
-- 顺序即依赖，向上下调整前先读这里：
--   config.options   最先生效（含 mapleader 与全局选项）
--   config.preload   插件预置的 g: 变量（必须在插件被 source 之前设置）
--   packages         插件进入 runtimepath
--   lsp              服务器配置 + LspAttach（需要插件库已就位）
--   plugins          各插件 setup（自动遍历 plugins/config/）
--   theme            配色（必须在 plugins 之后，否则插件 setup 会覆盖主题）
--   config.autocmds  自动命令
--   config.keymaps   最后：需要插件命令与所有模块就绪
require( 'config.options' )
require( 'config.preload' )
require( 'packages' )
require( 'lsp' )
require( 'plugins' )
require( 'theme' )
require( 'config.autocmds' )
require( 'config.keymaps' )
