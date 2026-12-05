# lua/config/

全局行为。**不含任何插件 setup**（本文件在插件加载前执行，require 插件会拿到未初始化的模块）。

| 文件/目录 | 管什么 |
|---|---|
| `options.lua` | 全局选项：leader、termguicolors、默认 8 空格、折叠、搜索 |
| `preload.lua` | 插件预置的 `g:` 变量（必须在 packages 之前） |
| `keymaps/` | 所有键位，按领域分文件 |
| `autocmds/` | 自动命令，按用途分文件 |

加键位 → `keymaps/`；加自动命令 → `autocmds/`；加全局选项 → `options.lua`。
