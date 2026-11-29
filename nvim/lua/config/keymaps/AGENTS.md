# keymaps/

一个领域一个文件，`init.lua` 自动遍历（**加文件即生效，不用登记**）。

| 文件 | 领域 |
|---|---|
| `files.lua` | 保存/退出、文件树、常用目录、quickfix |
| `search.lua` | telescope、诊断、nohl |
| `window.lua` | 分屏、标签页、跨窗口移动/缩放（smart-splits） |
| `edit.lua` | 跳转、移动行、注释、括号、折叠、**补全入口 `<C-CR>`** |
| `runner.lua` | code_runner |
| `terminal.lua` | 终端模式 |

写映射一律 `km(mode, lhs, rhs, { desc = ... })`，**`desc` 必填**（which-key 与 smoke 依赖它）。
路径常量放 `lua/util/paths.lua`，不要写死在映射里。
