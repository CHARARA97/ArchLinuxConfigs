-- 插件配置加载器：遍历 plugins/config/ 下的文件，一个文件配一个插件。
-- 加文件即生效，不需要登记。
-- 单个插件配置失败只提示、不中断启动。

local files = vim.api.nvim_get_runtime_file( "lua/plugins/config/*.lua", true )
table.sort( files )

for _, path in ipairs( files ) do
        local name = vim.fn.fnamemodify( path, ":t:r" )
        if name ~= "init" then
                local ok, err = pcall( require, "plugins.config." .. name )
                if not ok then
                        vim.notify( "[plugins] " .. name .. " 加载失败:\n" .. tostring( err ), vim.log.levels.ERROR )
                end
        end
end

-- 注册懒加载规则（只建 autocmd，不立即加载任何插件）
require( "plugins.lazy" ).setup()
