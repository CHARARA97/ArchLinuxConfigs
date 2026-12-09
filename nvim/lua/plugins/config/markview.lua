-- markview：只渲染真实 markdown 文件，不接管 LSP 浮窗。
-- 原因：官方说 markview 对 wrap 支持有限（建议 nowrap），而 hover 浮窗必然 wrap=true、
--       宽度由内容决定（实测 22 列），它的分隔线按窗口宽度生成会溢出折行。
--       preview.condition 返回 true 又会覆盖 ignore_buftypes 的 nofile 保护，所以保持默认。
-- 浮窗里的 markdown 交给 nvim 自带语法高亮即可。

-- require( "markview" ).setup( {
--         footnotes = { enable = false },
--         latex     = { enable = false },
-- } )
