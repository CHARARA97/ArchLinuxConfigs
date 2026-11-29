# lua/util/

被多处复用的纯逻辑。**不 require 插件、不产生副作用、不挂 `_G`**。

| 文件 | 导出 | 被谁用 |
|---|---|---|
| `comment.lua` | `comment_line()` `prefix()` `target_column()` | `config/keymaps/edit.lua` |
| `brackets.lua` | `pad()` | `config/keymaps/edit.lua` |
| `quickfix.lua` | `toggle()` | `config/keymaps/files.lua` |
| `paths.lua` | 目录常量 + `cd()` | `config/keymaps/files.lua` |

键位里用 `function() require("util.x").y() end` 延迟取模块，不要在文件顶部 require。
