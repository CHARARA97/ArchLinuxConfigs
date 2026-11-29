# scripts/

| 文件 | 用途 |
|---|---|
| `smoke.sh` | 在隔离的 XDG 环境里加载一遍配置并跑断言，不污染工作区 |
| `smoke_spec.lua` | 断言本体 |

**改动任何配置后跑 `scripts/smoke.sh`**，退出码非 0 即有问题。

`smoke_spec.lua` 里有几张「配置即事实」的表，加东西时要同步：
- `EXPECT_INDENT` —— 每种语言的期望缩进
- `SERVERS` 相关 —— 三组名单的完整性、LOCAL 不许混进 MASON
- 「补全契约」—— 不许开自动触发、`<C-space>` 不许被占用、`<C-.>` 必须不存在
