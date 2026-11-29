---- 插件同步与运行时杂项 -------------------------------------------------------------------------

---- :Syu —— 同步 vim.pack 管理的插件 -------------------------------------------------------------
vim.api.nvim_create_user_command( "Syu", function()
        require( "vim.pack" ).update()
end, { desc = "Sync plugins using vim.pack" } )

---- treesitter parser 的安装与更新都是手动操作 ----------------------------------------------------
---- 以前在 VimEnter 里跑 `silent! TSUpdate`：实测平时只花 0.08s（本地比对，不联网），
---- 但一旦真的有 parser 需要更新，它会在**启动时**下载并编译，把启动卡住且不提示 ——
---- 所以改成手动。命令由 nvim-treesitter 自带，这里不重复定义：
----   :TSInstall <语言>   安装
----   :TSUpdate           更新已装的
---- 什么时候该跑一次：升级过 nvim 大版本之后（parser ABI 变了会报错）。
