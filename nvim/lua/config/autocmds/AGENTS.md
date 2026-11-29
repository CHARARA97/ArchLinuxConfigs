# autocmds/

一个用途一个文件，`init.lua` 自动遍历（加文件即生效，不用登记）。

| 文件 | 管什么 |
|---|---|
| `misc.lua` | `:Syu` 命令（插件同步）；treesitter 更新是手动的，别加回自动执行 |
| `view.lua` | 折叠/光标位置持久化（mkview / loadview） |

不要在这里加「某文件类型的缩进/换行」——那是 `after/ftplugin/` 的职责。
