-- 懒加载注册表：需要时才加载插件，触发条件是自然发生的文件事件。
--
-- 配置放哪：启动就加载的放 plugins/config/（自动遍历），懒加载的放 plugins/lazy/
--           （不自动遍历，由这里的规则在触发时 require）。
-- 为什么仓库地址不在 packages.lua：vim.pack.add 只认全局 opts.load，单个 spec 的 load
--           字段会被静默忽略，所以懒加载只能靠「不声明 + 触发时现调 vim.pack.add」。

local M = {}

-- 已加载的插件，避免重复 add / setup
local loaded = {}

-- 懒加载插件的仓库地址（packages.lua 里不声明它们）
M.SOURCES = {
        ["lean.nvim"]     = "https://github.com/Julian/lean.nvim",
        ["obsidian.nvim"] = "https://github.com/obsidian-nvim/obsidian.nvim",
}

--- 加载插件并执行它的配置模块
---@param plugin string 仓库名，与 M.SOURCES 的键一致
---@param config_mod string|nil 配置模块名，如 "plugins.lazy.lean"
---@return boolean
function M.load( plugin, config_mod )
        if loaded[plugin] then return true end

        local src = M.SOURCES[plugin]
        if not src then
                vim.notify( "[lazy] 没有登记 " .. plugin .. " 的 src", vim.log.levels.ERROR )
                return false
        end

        local ok, err = pcall( vim.pack.add, { { src = src } }, { load = true, confirm = false } )
        if not ok then
                vim.notify( string.format( "[lazy] %s 加载失败：%s", plugin, tostring( err ) ), vim.log.levels.ERROR )
                return false
        end
        loaded[plugin] = true

        if config_mod then
                local ok2, err2 = pcall( require, config_mod )
                if not ok2 then
                        vim.notify( string.format( "[lazy] %s 的配置 %s 执行失败：%s", plugin, config_mod, tostring( err2 ) ),
                                vim.log.levels.ERROR )
                        return false
                end
        end
        return true
end

function M.is_loaded( plugin )
        return loaded[plugin] == true
end

-- 规则字段：
--   plugin   仓库名（与 M.SOURCES 的键一致）
--   config   配置模块（plugins/lazy/xxx.lua）
--   event    autocmd 事件
--   pattern  可选，如 "*.lean"
--   once     可选，触发后取消该 autocmd，默认 true
local RULES = {
        -- lean：打开 .lean 文件才加载（启动白等 5.4ms）
        {
                plugin  = "lean.nvim",
                config  = "plugins.lazy.lean",
                event   = { "BufRead", "BufNewFile" },
                pattern = "*.lean",
        },
        -- obsidian：打开 markdown 才加载（启动占 12ms，只有写笔记用得上）
        -- {
        --         plugin  = "obsidian.nvim",
        --         config  = "plugins.lazy.obsidian",
        --         event   = { "BufRead", "BufNewFile" },
        --         pattern = "*.md",
        -- },
}

function M.setup()
        for _, rule in ipairs( RULES ) do
                vim.api.nvim_create_autocmd( rule.event, {
                        pattern  = rule.pattern,
                        once     = rule.once ~= false,
                        callback = function() M.load( rule.plugin, rule.config ) end,
                        desc     = "lazy: " .. rule.plugin,
                } )
        end
end

return M
