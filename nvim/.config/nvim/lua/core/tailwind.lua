local M = {}

local config_files = {
    'tailwind.config.js',
    'tailwind.config.cjs',
    'tailwind.config.mjs',
    'tailwind.config.ts',
    'tailwind.config.cts',
    'tailwind.config.mts',
}

-- Keep Tailwind inside its frontend package rather than scanning an entire
-- Git repository (including Rust target directories and generated assets).
function M.root(filename)
    local dir = vim.fs.dirname(filename)
    while dir do
        for _, name in ipairs(config_files) do
            if vim.uv.fs_stat(dir .. '/' .. name) then
                return dir
            end
        end
        local file = io.open(dir .. '/package.json', 'r')
        if file then
            local contents = file:read '*a'
            file:close()
            local ok, package = pcall(vim.json.decode, contents)
            if ok and type(package) == 'table' then
                for _, field in ipairs { 'dependencies', 'devDependencies', 'peerDependencies' } do
                    local deps = package[field]
                    if type(deps) == 'table' and (deps.tailwindcss or deps['@tailwindcss/vite'] or deps['@tailwindcss/postcss']) then
                        return dir
                    end
                end
            end
        end
        if vim.uv.fs_stat(dir .. '/.git') then
            return
        end
        local parent = vim.fs.dirname(dir)
        if parent == dir then
            return
        end
        dir = parent
    end
end

function M.root_dir(buf, on_dir)
    local root = M.root(vim.api.nvim_buf_get_name(buf))
    if root then
        on_dir(root)
    end
end

return M
