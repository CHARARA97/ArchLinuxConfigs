# autocmds/

一个用途一个文件，`init.lua` 自动遍历（加文件即生效，不用登记）。

| 文件 | 管什么 |
|---|---|
| `misc.lua` | `:Syu` 命令（插件同步）；treesitter 更新是手动的，别加回自动执行 |
| `view.lua` | 折叠/光标位置持久化（mkview / loadview） |
| `wrap.lua` | 软换行默认关，只有 text / markdown / gitcommit 开 |

不要在这里加「某文件类型的缩进」——那是 `after/ftplugin/` 的职责。

**换行（'wrap'）是例外**：它是**窗口**选项，某个窗口开过 txt 之后会一直保持 true，
切到别的 buffer 不会自动恢复。ftplugin 管不住这种跨 buffer 的残留状态，所以 `wrap.lua`
在每次 FileType 时重置。
