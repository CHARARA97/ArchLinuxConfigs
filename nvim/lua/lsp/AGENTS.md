# lua/lsp/

只做编排：**启用名单 + 通用 attach 行为 + 极少数语言特例**。不放服务器配置本体。

| 服务器配置在哪 | 什么时候用 |
|---|---|
| `lsp/<服务器名>.lua`（仓库根） | lspconfig 没收录的，自己写 |
| 什么都不用建 | lspconfig 已收录且默认值够用 ← 大多数情况 |
| `after/lsp/<服务器名>.lua` | 要覆盖 lspconfig 的默认值 |

名单分三组，**选错会报错**：

| 组 | 含义 | 谁来装 |
|---|---|---|
| `MASON` | lspconfig 收录、mason 有包 | `ensure_installed` 自动装 |
| `LOCAL` | 本仓库 `lsp/` 下自写的 | 系统包管理器 |
| `SYSTEM` | lspconfig 收录但要用系统版 | 系统包管理器 |

自己写的服务器只能进 `LOCAL`；进 `MASON` 会每次启动弹
`Server "xxx" is not a valid entry in ensure_installed`。

clangd 的头/源切换特例在本文件底部——不要改成 `after/lsp/clangd.lua` 的 `on_attach`，
那会整体覆盖 lspconfig 的 on_attach 并丢掉它注册的命令。
