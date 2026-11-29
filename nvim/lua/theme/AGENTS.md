# lua/theme/

| 文件 | 用途 |
|---|---|
| `init.lua` | 切换命令（`:Toku` `:One` `:Sing` `:Theme`）、Cursor 高亮、插件高亮重应用 |
| `palette.lua` | 两个主题共用的色值 —— 改共用色只改这里 |
| `tokyonight.lua` / `onedark.lua` / `singularity.lua` | 各自配色 |

`init.lua` 里的 `PLUGIN_HIGHLIGHTS`：应用主题时 `tokyonight.load()` 会 `hi clear`，
把插件在 setup 时定义的默认高亮擦掉（实测 blink 的 `BlinkCmpMenuSelection` 会消失）。
新增插件若发现高亮缺失，把它的 `xxx.highlights` 模块加进这张表。
