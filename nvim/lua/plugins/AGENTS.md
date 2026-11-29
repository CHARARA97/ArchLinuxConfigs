# lua/plugins/

| 文件 | 用途 |
|---|---|
| `init.lua` | 遍历 `config/*.lua` 自动加载（加文件即生效），单个失败只 notify 不中断 |
| `config/` | 一个文件配一个插件 |

依赖声明**不在**这里，在 `lua/packages.lua`。
配置没生效时先看 `:messages`（加载器会 notify），再跑 smoke。
