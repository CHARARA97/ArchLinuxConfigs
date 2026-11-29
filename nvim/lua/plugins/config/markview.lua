---- markview.nvim：Markdown 渲染（仅用于真实文件 buffer）--------------------------------------
----
---- 【为什么不再渲染 LSP 浮窗】
---- 之前这里加过 preview.condition + FileType autocmd，想让 K 的帮助窗也渲染 markdown。
---- 但官方文档明确说明 markview「对换行文本(wrap)的支持有限，建议 nowrap」
---- （:h markview.nvim-preview；README 的 "It is recommended to use nowrap"），
---- 而 LSP hover 浮窗必然是 wrap=true，且宽度由内容驱动（实测只有 22 列）——
---- markview 的分隔线长度按窗口宽度算（horizontal_rules.parts[].repeat_amount），
---- 一到窄窗就溢出折行，表现为「横线渲染到了下一行」、列表项错位。
---- 官方没有提供按窗口类型关闭装饰元素的配置项，condition 返回 true 又会覆盖
---- preview.ignore_buftypes 的 nofile 保护，因此这里回到默认：浮窗交给 nvim 自带的
---- markdown 语法高亮，不再由 markview 接管。
----
---- 自定义部分只剩原有的两项禁用（脚注 / LaTeX 公式）。

require( "markview" ).setup( {
        footnotes = { enable = false },
        latex     = { enable = false },
} )
