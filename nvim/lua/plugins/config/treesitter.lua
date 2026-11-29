---- nvim-treesitter（main 分支）-------------------------------------------------------------------
---- 注意版本差异：main 分支的 setup() 只认 install_dir，早期 master 的 ensure_installed /
---- highlight.enable / indent.enable / incremental_selection 全部已被移除，写了不生效（已核对已装源码）。
---- parser 用 :TSInstall <语言> 一次性安装、:TSUpdate 手动更新（不做启动时自动更新，见 config/autocmds/misc.lua）；
---- 安装目录默认就是 stdpath('data')/site，故不再调 setup。
---- 若要改 parser 目录：require('nvim-treesitter').setup{ install_dir = '...' }

---- 高亮：main 分支不自动启动，需要按 FileType 手动 start -----------------------------------------
vim.api.nvim_create_autocmd( "FileType", {
        callback = function( args )
                pcall( vim.treesitter.start, args.buf )
        end,
} )

---- 自定义 directive：把 capture 的范围裁到"第一个词" ---------------------------------------------
---- 用途：@tparam T / @retval 0 这类「标签 + 名字」在 doxygen grammar 里没被建模，名字落在 ---------
---- (description) 节点里而不是 (identifier)，只能抓整个 description 再用本 directive 裁到第一个词 -----
---- 配合 after/queries/doxygen/highlights.scm 使用（两者必须同时存在，缺一个会把整段描述染色） ------
vim.treesitter.query.add_directive( "first-word!", function( match, _, source, pred, metadata )
        local id    = pred[2]
        local nodes = match[id]
        local node  = nodes and nodes[1]
        if not node then return end
        local word = vim.treesitter.get_node_text( node, source ):match( "^%S+" )
        if not word then return end
        local sr, sc = node:range()
        metadata[id] = metadata[id] or {}
        metadata[id].range = { sr, sc, sr, sc + #word }
end, { force = true } )

---- 汇编 filetype 映射：.asm 用 Intel(nasm)，.s/.S 保持 GAS(asm) ----------------------------------
vim.filetype.add( {
        extension = {
                asm = "nasm",
        },
} )
