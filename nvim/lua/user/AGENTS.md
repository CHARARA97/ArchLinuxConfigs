# lua/user/

`:checkhealth user` 的实现。只读检查，**不改任何配置**。

配置"看起来没生效"时先跑它：会报插件是否在盘、服务器是否安装、parser 缺哪些、blink 走的哪个实现。
加新检查项就加一个 `h.start(...)` 段落。
