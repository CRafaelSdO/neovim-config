local M = {}

---@class StackMeta
---@field parsers string[] Tree-sitter parsers list
---@field lsps? string[] LSP list (opcional)
---@field linters? string[] Linting tools list (opcional)
---@field formatters? string[] Formatters list (opcional)

-- In this table, the keys are the filetypes recognized by Neovim.
---@type table<string, StackMeta>
M.stacks = {
    c = {
        parsers = { "c" },
        lsps = { "clangd" },
        formatters = { "clang_format" },
    },

    cpp = {
        parsers = { "cpp" },
        lsps = { "clangd" },
        formatters = { "clang_format" },
    },
}

-- In this table, the keys are the LSPs defined in 'stacks', and the values are their respective configurations.
M.lsps_opts = {
    clangd = {
        cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
        },

        init_options = {
            usePlaceholders = true,
            completeUnimportes = true,
            semanticHighlighting = true,
        },
    },
}

return M
