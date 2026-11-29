---- 键位入口 -------------------------------------------------------------------------------------
---- 约定：lua/config/keymaps/<领域>.lua，一个领域一个文件，丢进目录即生效，不用再登记 -----------
local files = vim.api.nvim_get_runtime_file( "lua/config/keymaps/*.lua", true )
table.sort( files )

for _, path in ipairs( files ) do
        local name = vim.fn.fnamemodify( path, ":t:r" )
        if name ~= "init" then
                local ok, err = pcall( require, "config.keymaps." .. name )
                if not ok then
                        vim.notify( "[keymaps] " .. name .. " 加载失败:\n" .. tostring( err ), vim.log.levels.ERROR )
                end
        end
end
