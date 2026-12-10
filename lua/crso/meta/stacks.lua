local M = {}

---@type table<string, StackMeta>
M._stacks = {
    vim = {
        parsers = { "vim" },
    },

    help = {
        parsers = { "vimdoc" },
    },

    query = {
        parsers = { "query" },
    },

    markdown = {
        parsers = { "markdown", "markdown_inline" },
        lsps = { "marksman" },
        linters = { "markdownlint" },
        formatters = { "prettier" },
    },

    lua = {
        parsers = { "lua" },
        lsps = { "lua_ls" },
        linters = { "luacheck" },
        formatters = { "stylua" },
    },
}

M._lsps_opts = {
    lua_ls = {
        settings = {
            Lua = {
                diagnostics = { globals = { "vim" } },

                workspace = {
                    library = vim.api.nvim_get_runtime_file("", true),
                    checkThirdParty = false,
                },

                telemetry = { enable = false },
            },
        },
    },
}

local function is_non_empty_list(value)
    return type(value) == "table" and #value > 0
end

local ok, _local = pcall(require, "crso.meta.local_stacks")

if ok and type(_local) == "table" then
    if type(_local.stacks) == "table" then
        for ft, _stack in pairs(_local.stacks) do
            if type(_stack) ~= "table" or (M._stacks[ft] == nil and not is_non_empty_list(_stack.parsers)) then
                vim.notify(string.format("Invalid stack '%s', ignoring...", ft), vim.log.levels.WARN)
            else
                local temp_stack = vim.deepcopy(M._stacks[ft] or {})

                if is_non_empty_list(_stack.parsers) then
                    temp_stack.parsers = vim.deepcopy(_stack.parsers)
                elseif _stack.parsers ~= nil then
                    vim.notify(string.format("Invalid parsers in stack '%s', ignoring...", ft), vim.log.levels.WARN)
                end

                if type(_stack.lsps) == "table" then
                    temp_stack.lsps = vim.deepcopy(_stack.lsps)
                end

                if type(_stack.linters) == "table" then
                    temp_stack.linters = vim.deepcopy(_stack.linters)
                end

                if type(_stack.formatters) == "table" then
                    temp_stack.formatters = vim.deepcopy(_stack.formatters)
                end

                M._stacks[ft] = temp_stack
            end
        end
    end

    if type(_local.lsps_opts) == "table" then
        for lsp, opts in pairs(_local.lsps_opts) do
            if type(opts) == "table" then
                M._lsps_opts[lsp] = vim.tbl_deep_extend("force", M._lsps_opts[lsp] or {}, opts)
            elseif type(opts) == "function" then
                M._lsps_opts[lsp] = opts
            else
                vim.notify(string.format("Invalid opts for LSP '%s', ignoring...", lsp), vim.log.levels.WARN)
            end
        end
    end
end

-- Extends a list-like table with the values of another list-like table that aren't on it yet.
--
-- NOTE: This mutates dst!
-- @param dst string[] List which will be modified and appended to
-- @param src string[] List from which values will be inserted
local function list_extend(dst, src)
    for _, value in ipairs(src) do
        if not vim.tbl_contains(dst, value) then
            table.insert(dst, value)
        end
    end
end

function M:parsers()
    local parsers = {}

    for _, stack in pairs(self._stacks) do
        list_extend(parsers, stack.parsers)
    end

    return parsers
end

function M:lsps()
    local lsps = {}

    for _, stack in pairs(self._stacks) do
        if stack.lsps then
            list_extend(lsps, stack.lsps)
        end
    end

    return lsps
end

function M:lsps_opts()
    local lsps_opts = {}

    for _, stack in pairs(self._stacks) do
        if stack.lsps then
            for _, lsp in ipairs(stack.lsps) do
                if not lsps_opts[lsp] then
                    lsps_opts[lsp] = self._lsps_opts[lsp] or {}
                end
            end
        end
    end

    return lsps_opts
end

function M:linters_by_ft()
    local linters_by_ft = {}

    for ft, stack in pairs(self._stacks) do
        if stack.linters then
            linters_by_ft[ft] = stack.linters
        end
    end

    return linters_by_ft
end

function M:formatters_by_ft()
    local formatters_by_ft = {}

    for ft, stack in pairs(self._stacks) do
        if stack.formatters then
            formatters_by_ft[ft] = stack.formatters
        end
    end

    return formatters_by_ft
end

return M
