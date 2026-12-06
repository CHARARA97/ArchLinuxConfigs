# noctalia

[Noctalia Shell](https://noctalia.dev) v5.x 的配置，通过软链接接管本机文件。

## 结构

| 仓库内容 | 链接到 | 说明 |
|---|---|---|
| `config.toml` | `~/.config/noctalia/config.toml` | 手写层，Noctalia 只读它 |
| `palettes/` | `~/.config/noctalia/palettes/` | 自定义调色板（`[theme] custom_palette` 用） |
| `settings.toml` | `~/.local/state/noctalia/settings.toml` | GUI 覆盖层，**优先级最高**；Noctalia 会写穿软链 |
| `colorschemes/`（可选） | `~/.config/noctalia/colorschemes/` | App Theming 生成/自定义的配色方案 |
| `hooks/`（可选） | `~/.config/noctalia/hooks/` | `[hooks]` 里引用的自定义脚本 |
| `local-plugins/`（可选） | `~/.local/share/noctalia/plugins/` | 手写/手装的插件（`local` source） |

Noctalia 的优先级：内置默认 < `/etc/xdg/noctalia/` < `~/.config/noctalia/*.toml` < `settings.toml`。

## 设置都住在哪

| 你改了 | 存到哪 | 本仓库 |
|---|---|---|
| 顶栏/组件实例的细项（图标、字号、胶囊、长度…） | `settings.toml` 的 `[widget.<id>]` | ✅ |
| 顶栏布局（左中右有哪些 widget） | `settings.toml` 的 `[bar.<name>]` | ✅ |
| 插件参数（录制码率、dropkitty 的 kitty_conf…） | `settings.toml` 的 `[plugin_settings."author/plugin"]` | ✅ |
| 启用哪些插件 / 自动更新 / 额外插件源 | `settings.toml` 的 `[plugins]` | ✅ |
| 桌面组件、锁屏组件、快捷键、热角、键位 | `settings.toml` 的 `[desktop_widgets]`、`[lockscreen_widgets]`、`[control_center]`、`[hot_corners.*]`、`[keybinds]` | ✅ |
| 主题、壁纸路径、字体、启动项 | `settings.toml` 的 `[theme]`、`[wallpaper]`、`[bar.*]`、`[shell]` | ✅ |
| 插件清单里写的默认值/手写配置 | `config.toml` | ✅ |
| 插件自己做的持久化（少数插件才有，如 terminal-widgets 的卡片/布局 `store.json`） | `~/.local/state/noctalia/plugins/data/<author>/<plugin>/` | ❌ 默认不同步 |
| 主题模板勾选、最近使用、通知/剪贴板历史、屏幕使用统计 | `state.toml`、`*.enc`、`*.json` | ❌ 运行期数据 |
| 壁纸图片、头像图片本身 | 你自己的目录 | ❌ 不在配置里 |

绝大多数“自定义详细设置”落在 `settings.toml`，所以它一链上就全同步了。

## 链接

```sh
cd ~/ArchLinuxConfigs/noctalia
./link.sh                  # 本机：建立/修复软链
./link.sh --no-settings    # 不接管 settings.toml（这台机器保留自己的 GUI 覆盖）
./link.sh --clean-legacy   # 顺带把 v4 遗留（settings.json / plugins.json / QML 插件）挪走
./link.sh --dry-run        # 只看不动
```

`link.sh` 是幂等的：已经是软链就跳过；目标位置是真实文件就先备份成 `*.bak.<时间戳>` 再建链。
它还会把旧的 `noctalia-config.toml` 挪走——它和 `config.toml` 会被同时加载，而且按字母序排在后面、优先级更高，留着会让你的修改“不生效”。

## 同步

```sh
./sync.sh                 # 检查软链 -> 校验配置 -> 提交 -> 拉取变基 -> 推送
./sync.sh -m "改了什么"    # 自定义提交信息
./sync.sh --dry-run       # 只看要提交什么
./sync.sh --no-push       # 只本地提交
```

只提交本目录，仓库里 niri/、nvim/ 等其它改动不会被带进去。如果 `settings.toml` 的软链
被换成了普通文件，脚本会先报错并让你跑 `link.sh`。

## 每台机器要自己改的键

`settings.toml` 是两台机器共用的，下面这些跟机器/显示器强相关，换机器后按实际改一遍：

- `[wallpaper] directory`、`[wallpaper.default] path`、`[wallpaper.last] path`、`[wallpaper.monitors.<接口>]`（例如 `HDMI-A-1`）
- `[shell] avatar_path`
- `[plugin_settings."lowcache/dropkitty"] kitty_conf`
- `[plugin_settings."noctalia/screen_recorder"] resolution`
- `[lockscreen_widgets]` 里带 `@<接口>` 后缀的 widget id
- `[shell.launcher] pinned`（装的软件不同）
- 字体（`Noto Sans CJK SC` 之类，没装会回退）

不想共享 GUI 覆盖层的话，另一台机器用 `./link.sh --no-settings`，那边继续用本地 `settings.toml`。

## 不要提交

都在 `~/.local/state/noctalia/`，属于运行期数据或可重下内容：

`state.toml`、`notification_history.enc`、`notification_history_assets/`、`clipboard/`、
`screen_time.json`、`usage_counts.json`、`recently_used.json`、`community-*/`、
`plugin-cache/`、`plugins/sources/`（几十 MB 的 git 缓存）、`plugins/materialized/`、
`plugins/data/`（歌词缓存等）、`screen_recorder/`、`instance.id`、`.setup-complete`。

`~/.config/noctalia/` 里的 `settings.json`、`plugins.json`、`plugins/*.qml` 是 v4 格式遗留，
v5 用 `plugin.toml` + Luau，已经不再读取；用 `./link.sh --clean-legacy` 处理掉。

## 全新机器（没有配置）

```sh
git clone git@github.com:CHARARA97/ArchLinuxConfigs.git ~/ArchLinuxConfigs
cd ~/ArchLinuxConfigs/noctalia && ./link.sh
noctalia config validate
```
