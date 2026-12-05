-- 插件预置变量：必须在 packages 之前设置。
-- 原因：有些插件在自身 plugin/ 目录被 source 时就读这些 g: 变量，晚了不生效。
-- 本文件在 init.lua 里紧跟在 options 之后、packages 之前。

-- vim-wordmotion：w/b/e/ge/iw/aw 按「驼峰 + 下划线」切分
-- 留空字符串 = 直接覆盖原生键；想让原生键保留、只加前缀就写 "<leader>"
vim.g.wordmotion_prefix = ""

-- 逐项改键或禁用：值是替换后的 lhs，空字符串表示禁用该项
vim.g.wordmotion_mappings = {}

-- 置 true 则完全不创建默认映射，只用 <Plug>WordMotion_* 自己绑
vim.g.wordmotion_nomap = false

-- 额外当作「空格」的字符（Vim 正则，必须匹配单个字符）
-- WARNING: 不要设成空表 {}。那会顶掉插件内置默认（字母间的 -、字母数字间的 _），
--          导致下划线和连字符不再切分。要追加规则才设成非空列表。
-- vim.g.wordmotion_spaces = { "\\a\\zs\\.\\ze\\a" }

-- 大写 motion（W/E/B/gE/aW/iW）的额外空白
-- 留空 = 这几项保持原生行为、不覆盖；填任意值会让它们也按本插件规则走
vim.g.wordmotion_uppercase_spaces = {}
