# lua/

配置主体，按职责分层。每个子目录有自己的 AGENTS.md。

| 目录 | 一句话 |
|---|---|
| `config/` | 全局选项 / 键位 / 自动命令 |
| `lsp/` | LSP 启用名单与通用 attach 行为 |
| `plugins/` | 插件配置加载器 + 每插件一个文件 |
| `theme/` | 配色 |
| `util/` | 不动插件、可复用的纯逻辑 |
| `user/` | `:checkhealth user` |
| `experiments/` | **不被加载**的存档 |

`packages.lua` 是唯一的插件依赖清单，改插件先去那里。
