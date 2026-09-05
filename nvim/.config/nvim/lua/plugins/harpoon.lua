local function picker()
    local list = require('harpoon'):list()
    local root = list.config.get_root_dir()
    local paths = {}
    -- Removed entries can leave holes: ipairs would hide later marks.
    for i = 1, list:length() do
        local item = list.items[i]
        if item and item.value ~= '' then
            local path = require('plenary.path'):new(item.value)
            paths[#paths + 1] = path:is_absolute() and item.value or vim.fs.joinpath(root, item.value)
        end
    end
    local conf = require('telescope.config').values
    require('telescope.pickers')
        .new({ cwd = root }, {
            prompt_title = 'Harpoon',
            finder = require('telescope.finders').new_table { results = paths },
            previewer = conf.file_previewer {},
            sorter = conf.generic_sorter {},
        })
        :find()
end

return {
    'ThePrimeagen/harpoon',
    branch = 'harpoon2',
    dependencies = { 'nvim-lua/plenary.nvim', 'nvim-telescope/telescope.nvim' },
    keys = function()
        local keys = {
            {
                '<leader>H',
                function()
                    local harpoon = require 'harpoon'
                    harpoon.ui:toggle_quick_menu(harpoon:list())
                end,
                desc = 'Harpoon menu',
            },
            {
                '<leader>h',
                function()
                    require('harpoon'):list():add()
                end,
                desc = 'Harpoon add file',
            },
            { '<leader>fh', picker, desc = 'Find Harpoon files' },
        }
        for i = 1, 10 do
            keys[#keys + 1] = {
                '<C-' .. (i % 10) .. '>',
                function()
                    require('harpoon'):list():select(i)
                end,
                desc = 'Harpoon file ' .. i,
            }
        end
        return keys
    end,
    config = function()
        require('harpoon'):setup()
    end,
}
