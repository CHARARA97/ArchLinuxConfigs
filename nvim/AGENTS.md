# 目录地图

**只读你要改的那一个 AGENTS.md，不要通读全仓。** 每个目录都有自己的一份。

## 按任务找

| 想改什么 | 去哪儿 |
|---|---|
| 加/删插件、升级插件 | `lua/packages.lua`（唯一依赖清单） |
| 配置某个插件 | `lua/plugins/config/` |
| 加键位 | `lua/config/keymaps/` |
| 某文件类型的缩进/换行 | `after/ftplugin/` |
| 加/改语言服务器 | `lsp/` + `lua/lsp/init.lua` |
| 改配色 | `lua/theme/` |
| 全局选项（含 leader） | `lua/config/options.lua` |
| 自动命令 | `lua/config/autocmds/` |
| 被多处复用的逻辑 | `lua/util/` |
| 测试 / 体检 | `scripts/` + `lua/user/` |
| git 相关界面 | `lua/plugins/config/gitsigns.lua` / `octo.lua`（后者懒加载，`:Gh` 触发）|

## 铁律

1. 改完必须跑 `scripts/smoke.sh`（检查跨目录的不变量，输出末尾为「全部断言通过」即通过）。
2. 启动顺序有依赖，见 `init.lua` 顶部注释，别随意调换。
3. 不新增 `_G.xxx`，用 `lua/util/` 模块（smoke 会检查）。
4. 不手改 `nvim-pack-lock.json`；插件靠 `packages.lua` + `:Syu` 管理。
5. 加文件即生效的三个目录（`plugins/config/`、`config/keymaps/`、`config/autocmds/`）
   都靠文件名自动遍历，**不需要登记**；其余目录要在入口文件里显式 require。
