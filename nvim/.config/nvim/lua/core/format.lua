local M = {}

function M.client(bufnr)
    local clients = vim.lsp.get_clients { bufnr = bufnr, method = 'textDocument/formatting' }
    -- Stable fallback when more than one language server can format a buffer.
    table.sort(clients, function(a, b)
        if a.name == b.name then
            return a.id < b.id
        end
        return a.name < b.name
    end)
    local fallback
    for _, client in ipairs(clients) do
        if client.name == 'null-ls' then
            local sources = require 'null-ls.sources'
            local method = require('null-ls.methods').internal.FORMATTING
            if #sources.get_available(vim.bo[bufnr].filetype, method) > 0 then
                return client
            end
        elseif not fallback then
            fallback = client
        end
    end
    return fallback
end

function M.format(bufnr, quiet)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    -- none-ls checks source availability in the current buffer's context.
    return vim.api.nvim_buf_call(bufnr, function()
        local client = M.client(bufnr)
        if not client then
            if not quiet then
                vim.notify('No formatter available for this buffer', vim.log.levels.INFO)
            end
            return false
        end
        vim.lsp.buf.format { bufnr = bufnr, id = client.id, async = false, timeout_ms = 3000 }
        return true
    end)
end

return M
