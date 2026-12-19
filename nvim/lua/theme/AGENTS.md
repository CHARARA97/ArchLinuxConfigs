# lua/theme/

| 文件 | 用途 |
|---|---|
| `init.lua` | 入口：应用 Obsidian 底色 → 光标 → 插件高亮 → 叠语法层；`ColorScheme` 自动命令；`:Obsidian` / `:Sing` / `:Theme` 命令 |
| `obsidian.lua` | **只负责界面底色**：调色板 + 逐组高亮表 + `apply()`；色源是 kitty 的 minimal-obsidian；语法组不写在这里 |
| `singularity.lua` | **只负责语法高亮**：调色板 + 18 个语义块 + `apply_syntax()`，语法组保持原样，不改 |

## 架构

```
Obsidian（UI：背景 / 状态栏 / 浮窗 / 诊断 / 插件集成色）
       ↓
ColorScheme 自动命令  →  光标 → 插件默认高亮 → 叠 Singularity 语法组
       ↓
最终画面 = Obsidian 的界面 + Singularity 的语法
```

`init.lua` 里的 ColorScheme 自动命令**必须在任何 `:colorscheme` 之前注册**，否则对已加载的主题无效（社区通行做法）。

## 高亮优先级

```
VIM syntax 50  <  TS treesitter 100  <  LSP semantic_tokens 125
```

`singularity.lua` 各块的「捕获清单」用 `TS` / `LSP` / `VIM` 标注来源层。同一位置 LSP 会盖住 TS；`@lsp.type.*` 清空（`= {}`）才能让它露出 treesitter 的颜色。

## 修改指引

- 改界面色 → `obsidian.lua` 的调色板 `C`，或在 `H` 表中改对应那一行
- 改语法色 → `singularity.lua` 的调色板 `C`
- 改某个语义 → 该块里的 `local` 变量（一处影响该块所有相关组）
- 加新语义 → 参照相邻块：捕获清单 + 共享变量 + 例外项
- 独立主题的色源是 kitty `themes/minimal-obsidian.conf`，改底色时同步参考那份文件

## 插件的默认高亮

`init.lua` 的 `PLUGIN_HIGHLIGHTS` 表：`hi clear` / 切主题会把插件 setup 时定义的默认高亮擦掉（实测 blink 的 `BlinkCmpMenuSelection` 会消失）。新增插件若发现高亮缺失，把它的 `xxx.highlights` 模块加进这张表。
