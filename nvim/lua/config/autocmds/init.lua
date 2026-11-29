---- 自动命令入口 ---------------------------------------------------------------------------------
---- 约定：config/autocmds/<用途>.lua，一个用途一个文件，丢进目录即生效，不用登记 --------------
---- （与 config/keymaps/、plugins/config/ 的加载方式保持一致）
local files = vim.api.nvim_get_runtime_file( "lua/config/autocmds/*.lua", true )
table.sort( files )

for _, path in ipairs( files ) do
        local name = vim.fn.fnamemodify( path, ":t:r" )
        if name ~= "init" then
                local ok, err = pcall( require, "config.autocmds." .. name )
                if not ok then
                        vim.notify( "[autocmds] " .. name .. " 加载失败:\n" .. tostring( err ), vim.log.levels.ERROR )
                end
        end
end
