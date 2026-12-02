local M = {}

-- Language-server fallback: one client, chosen deterministically, so two servers
-- that can both format a buffer never fight over it.
function M.lsp_client(bufnr)
    local clients = vim.lsp.get_clients { bufnr = bufnr, method = 'textDocument/formatting' }
    table.sort(clients, function(a, b)
        if a.name == b.name then
            return a.id < b.id
        end
        return a.name < b.name
    end)
    return clients[1]
end

function M.format(bufnr, quiet)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    local conform = require 'conform'
    if #conform.list_formatters_to_run(bufnr) > 0 then
        return conform.format { bufnr = bufnr, lsp_format = 'never', timeout_ms = 2000 }
    end
    local client = M.lsp_client(bufnr)
    if client then
        vim.lsp.buf.format { bufnr = bufnr, id = client.id, async = false }
        return true
    end
    if not quiet then
        vim.notify('No formatter available for this buffer', vim.log.levels.INFO)
    end
    return false
end

return M
