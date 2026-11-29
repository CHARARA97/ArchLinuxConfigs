# after/

nvim 标准机制：这里的配置在所有插件与自带 ftplugin **之后**生效，专门用来覆盖默认值。

| 子目录 | 用途 |
|---|---|
| `ftplugin/` | 某文件类型的局部设置（缩进、软换行），一个 ft 一个文件 |
| `lsp/` | 覆盖 lspconfig 提供的服务器默认值（只写要改的字段） |
| `queries/` | treesitter 查询覆盖（`cpp/`、`doxygen/`） |

加某语言缩进 → 建 `ftplugin/<ft>.lua`（3 行），并在 `scripts/smoke_spec.lua` 的
`EXPECT_INDENT` 里加一行，否则等于没验证。

项目里的 `.editorconfig` 优先级高于本目录（nvim 内置行为，不是冲突）。

三个子目录共用这一份说明，不各自再设 AGENTS.md（它们机制相同，分开放只会增加阅读成本）。
