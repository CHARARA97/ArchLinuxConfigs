---- 插件配置加载器 -------------------------------------------------------------------------------
---- 约定：lua/plugins/config/<名字>.lua 一个文件配一个插件，丢进目录即生效，不需要再登记 --------
---- 某个插件加载失败只提示、不中断整个启动（以前是裸 require，缺一个就全崩）--------------------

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
