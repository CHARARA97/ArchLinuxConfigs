require( 'obsidian' ).setup(
        {
                workspaces =
                {
                        {
                                name = "CHARARA97",
                                path = "~/Documents/Obsidian/CHARARA97",
                        },
                },
                frontmatter = { enabled = false },
                legacy_commands = false,
                -- 关掉 obsidian 自己的 markdown 渲染（callout / 嵌入等），只保留笔记跳转与搜索
                ui = { enable = false },
                footer = { enabled = false },
        }
)
