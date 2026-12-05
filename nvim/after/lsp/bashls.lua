-- bashls 的差异配置
-- nvim-lspconfig 默认只接 bash / sh，这里补上 zsh
return {
        filetypes = { "bash", "sh", "zsh" },
}
