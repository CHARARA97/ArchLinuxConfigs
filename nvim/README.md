# nvim 配置

Neovim 0.12+ 配置。插件用内置 `vim.pack` 管理，没有外部插件管理器。

> 给 AI agent 的导航：每个目录下有 `AGENTS.md`，按任务定位目录，**不要通读全仓**。

## 目录与职责

| 路径 | 一句话职责 |
|------|-----------|
| `init.lua` | 按阶段 require，不写逻辑 |
| `lua/packages.lua` | **唯一的插件依赖清单** |
| `lua/config/options.lua` | 全局选项（含 `mapleader`、`termguicolors`） |
| `lua/config/keymaps/` | 键位，一个领域一个文件 |
| `lua/config/autocmds/` | 自动命令，按用途分文件 |
| `lua/plugins/config/mason.lua` | mason（服务器安装器）+ mason-lspconfig（批量安装） |
| `lsp/` | nvim-lspconfig **没收录**的服务器（文件名即服务器名） |
| `after/lsp/` | 覆盖 lspconfig 默认值的差异配置 |
| `lua/lsp/init.lua` | 启用名单 + 通用 `LspAttach` 行为 |
| `lua/plugins/config/` | 一个文件配一个插件，丢进去就生效 |
| `lua/theme/` | 主题：`obsidian.lua` 界面底色 + `singularity.lua` 语法层 |
| `lua/util/` | 被多处复用的纯逻辑（注释/括号/quickfix/路径） |
| `lua/experiments/` | **不加载**的实验代码（存档用） |
| `after/ftplugin/` | 某文件类型的局部设置（缩进、软换行） |
| `after/queries/` | treesitter query 覆盖（doxygen / cpp） |
| `scripts/smoke.sh` | 冒烟测试：隔离环境加载一遍 + 断言 |
| `lua/user/health.lua` | `:checkhealth user` |

启动顺序即依赖，见 `init.lua` 顶部注释。

## 增删改 checklist

改动后统一跑 `scripts/smoke.sh`。它会检查下面这些**不变量**，把「有没有漏」从凭记性变成跑一条命令：

| 不变量 | 抓什么 |
|---|---|
| 所有配置模块都成功加载 | 配置文件语法错、`require` 写错 |
| 缩进符合 `EXPECT_INDENT` | 加语言忘了建 `after/ftplugin` |
| 非默认缩进都有 `after/ftplugin` 声明 | 缩进靠「碰巧」而不是显式配置 |
| 服务器配置齐全且已启用 | `SERVERS` 漏写 / 拼错 |
| lock 里没有未声明的插件 | 删插件时漏删目录 |
| `require` 目标都存在 | 删/改模块时漏改键位 |

### 加插件

1. `lua/packages.lua` 加一行 URL
2. 需要配置 → 新建 `lua/plugins/config/<名字>.lua`（丢进去就生效，不用登记）
3. 需要键位 → 加到 `lua/config/keymaps/` 下语义最接近的文件
4. 跑 `scripts/smoke.sh`

### 删插件（最容易漏的一项）

1. `lua/packages.lua` 删掉 URL
2. 删 `lua/plugins/config/<名字>.lua`
3. 删相关键位 —— 漏了的话 smoke 的「require 目标都存在」会兜底
4. **删插件目录** `~/.local/share/nvim/site/pack/core/opt/<名字>`
   （只删 lock 条目没用，`vim.pack` 下次启动会按磁盘目录重建 lock）
5. 跑 `scripts/smoke.sh`

### 加语言

1. `:LspInstall <服务器名>`（mason 会装到 `~/.local/share/nvim/mason` 并自动加进 PATH）；
   或 `clangd` / `jdtls` / `omnisharp` 这类用系统包管理器装
2. `lua/lsp/init.lua` 的 `SERVERS` 里加一行
3. lspconfig 没收录 → 建 `lsp/<服务器名>.lua`，**同时把它放进 `lua/lsp/init.lua` 的 `LOCAL` 组**
   （不要放 `MASON`）；要改 lspconfig 的默认值 → 建 `after/lsp/<服务器名>.lua` 只写要覆盖的字段
4. 缩进不是全局默认 8 → 建 `after/ftplugin/<filetype>.lua`
5. 在 `scripts/smoke_spec.lua` 的 `EXPECT_INDENT` 里加一行（不加就等于没验证）
6. `:TSInstall <parser>` 装语法高亮
7. 需要一键运行 → `lua/plugins/config/code_runner.lua` 加 filetype 命令
8. 跑 `scripts/smoke.sh`

### 其它常见改动

| 想改什么 | 改哪 |
|---|---|
| 键位 | `lua/config/keymaps/<领域>.lua`；新领域就新建文件 |
| 某文件类型的缩进 / 换行 | `after/ftplugin/<filetype>.lua`，别往全局 autocmd 里加分支 |
| 界面配色（Obsidian 底色） | `lua/theme/obsidian.lua` |
| 语法配色（Singularity 语法层） | `lua/theme/singularity.lua` |
| 自动命令 | `lua/config/autocmds/`，一个用途一个文件 |
| 复用逻辑 | `lua/util/` |

## 补全

补全由 [blink.cmp](https://github.com/Saghen/blink.cmp)（锁定 v1 稳定分支）提供，行为契约只有一条：

> **正常打字绝不弹出补全；只有按 `<C-CR>` 才拉出候选，并立即把第一项填进缓冲区。**

| 键 | 行为 |
|---|---|
| `<C-CR>` | 菜单未开 → 呼出候选 + 自动填入第一项；菜单已开 → 确认当前项 |
| `<C-n>` / `<C-p>` / `<Up>` / `<Down>` | 菜单打开时切换候选（blink preset） |
| `<C-y>` | 接受当前项 |
| `<C-e>` | 取消并撤销预填 |
| ~~`<C-space>`~~ | **被摘掉**——它是输入法切换键，blink 的默认绑定无 fallback，会连带弹菜单 |

实现要点（改之前先看）：

- `lua/plugins/config/blink.lua` 里把 `completion.trigger` 的**所有自动触发开关逐个关掉**，
  并用 `menu.auto_show = false` 兜底 —— 这两层任何一层漏了都会变成"打字时自己弹"。
- 补全入口键**不在** blink 的 `keymap` 里配：实测 blink 会解析 `<C-CR>` 但不真正绑定
  （它只绑了 `<Tab>`/`<S-Tab>`），所以改由 `lua/config/keymaps/edit.lua` 显式映射到 blink API。
- `<C-CR>` 依赖终端支持 kitty 键盘协议（termcode `\xff\x04\r`）。若你的终端不支持，
  Ctrl+Enter 会退化成普通回车。`scripts/smoke.sh` 里有断言检查两者可区分。
- **模糊匹配引擎设成 `prefer_rust`**：blink 默认的 `prefer_rust_with_warning` 会在预编译库
  缺失时**每次启动弹警告并卡住等 ENTER**。本机已用
  `cd ~/.local/share/nvim/site/pack/core/opt/blink.cmp && cargo build --release` 编译好
  （产物 `target/release/libblink_cmp_fuzzy.so`）。`:Syu` 更新 blink 后若版本不匹配会**静默**
  回退到 Lua 实现，不影响使用；想恢复 Rust 版重新跑一次上面的 cargo 命令即可。

## LSP 键位

Neovim 0.12 **已内置**这套（无需配置，attach 后自动可用）：

| 键 | 作用 | | 键 | 作用 |
|---|---|---|---|---|
| `gra` | 代码动作 | | `grr` | 查找引用 |
| `grn` | 重命名 | | `grt` | 类型定义 |
| `gri` | 转到实现 | | `grx` | 执行 codelens |
| `gO` | 文档符号 | | `K` | 悬停文档 |
| `<C-s>` | 签名帮助（插入模式） | | `gq` | 格式化 |

本配置只补内置没有的两个：`gd`（定义）、`gD`（声明），外加 clangd 专属的 `<leader>gs`（头/源切换）。

> `gr` 是 0.12 的**保留前缀**，不要再把 `gr` 单独映射成某个动作——否则 `gra`/`grn`/`grr`
> 都会变成有歧义的前缀，按完 `gr` 得等 `timeoutlen` 才决定走哪条。

## 常用命令

| 命令 | 作用 |
|------|------|
| `:Syu` | 同步/更新插件（`vim.pack.update`） |
| `:checkhealth user` | 体检：插件是否在盘、LSP 可执行文件是否存在、parser 是否安装 |
| `:Toku` / `:One` / `:Sing` | 切换主题（TokyoNight / Onedark / Singularity 自定义） |
| `:Theme` | 查看当前主题 |
| `:lsp restart` | 重启当前 buffer 的 LSP 客户端（0.12 内置） |
| `:LspInstall <服务器>` | 用 mason 装 LSP 服务器（服务器名同 lspconfig） |
| `:Mason` | mason 的图形界面：看已装/可装、更新、卸载 |
| `:Gh` | GitHub（octo.nvim，**懒加载**）：`:Gh pr list` / `:Gh issue list` / `:Gh review` |
| `:Gitsigns blame_line` | 看当前行的 git blame（gitsigns） |
| `:TSInstall <语言>` | 安装 treesitter parser |
| `:TSUpdate` | 更新已装的 parser（**手动**，不随启动自动跑） |
| `scripts/smoke.sh` | 冒烟测试，改动后跑一次 |

## 注意事项

- **没有 snacks.nvim**：原来的 snacks 只用到 7 个模块，已拆成独立插件
  `image.nvim`（图片）/ `nvim-notify`（通知）/ `dressing.nvim`（输入框）/
  `gitsigns.nvim`（git）/ `octo.nvim`（GitHub，懒加载）；`bigfile` 改为自写
  `lua/config/autocmds/bigfile.lua`；`quickfile` 未替代（它只优化启动首屏几 ms，与 bigfile 重叠）。
- **treesitter 是 main 分支**：没有 `ensure_installed` / `highlight.enable` / `indent.enable`，
  这些写了不生效，parser 用 `:TSInstall` 装。高亮由 `lua/plugins/config/treesitter.lua` 手动 start。
- **parser 的安装与更新都是手动**：不在启动时自动跑 `:TSUpdate`（否则真有更新时会卡住启动且无提示）。
  升级 nvim 大版本后建议手动跑一次，避免 parser ABI 不匹配。
- **mason 只装不用**：`mason.nvim` 负责把可执行文件放到 `mason/bin` 并注入 PATH，
  `automatic_enable = false`，所以**装了什么服务器 ≠ 启用了什么服务器**。
  启用决策只在 `lua/lsp/init.lua` 的三张名单里：

  | 名单 | 含义 | 谁来装 |
  |---|---|---|
  | `MASON` | lspconfig 收录、mason 有包的 | `ensure_installed` 自动装 |
  | `LOCAL` | 本仓库 `lsp/` 下自己写的（如 `dosini_ls`） | 系统包管理器 |
  | `SYSTEM` | lspconfig 收录但要用系统版（`clangd` 等） | 系统包管理器 |

  ⚠️ **自己写的服务器只能放 `LOCAL`**：mason-lspconfig 只认 lspconfig 收录的名字，
  放进 `MASON` 会在每次启动弹 `Server "xxx" is not a valid entry in ensure_installed`。
- **LSP 是显式启用**：装了 lspconfig 后 runtimepath 上有 400+ 份 `lsp/*.lua`，所以
  `lua/lsp/init.lua` 用固定名单启用，不会把没装服务器的配置也打开。新增语言记得加名单。
- **没有 lazy loading**：所有插件启动即加载。需要时可用 `vim.pack.add({src=...}, {load=false})`
  配合 `vim.cmd.packadd()` 按需加载。
- `lua/experiments/` 里的 `lua/experiments/mini_comment.lua` 未被加载（与 0.12 内置 `gcc` 冲突），仅存档。
