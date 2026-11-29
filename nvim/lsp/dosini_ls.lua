---- dosini_ls：INI / dosini ----------------------------------------------------------------------
---- 这个服务器 nvim-lspconfig 没有收录，所以必须在本仓库定义 ------------------------------------
return {
        cmd = { "dosini-lsp", "--stdio" },
        filetypes = { "dosini", "ini" },
        root_markers = { ".git" },
}
