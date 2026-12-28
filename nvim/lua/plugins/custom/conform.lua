return {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- load the plugin before saving
    config = function()
        local conform = require("conform")

        conform.setup({
            formatters_by_ft = {
                python = function(bufnr)
                    if require("conform").get_formatter_info("ruff_format", bufnr).available then
                        return { "ruff_organize_imports", "ruff_format" }
                    else
                        return { "isort", "black" }
                    end
                end,
                lua = { "stylua" },
                sql = { "pg_format" },
                yaml = { "prettier" },
                -- typstyle, via the LSP, strips the alignment: so it goes first
                typst = { "typst_mat", lsp_format = "first" },
            },

            formatters = {
                typst_mat = {
                    format = function(_, _, lines, callback)
                        callback(nil, require("typst_mat").align(lines))
                    end,
                },
            },

            -- when no formatter is setup for a filetype, fallback to formatting
            -- via the LSP. This is relevant e.g. for taplo (toml LSP), where the
            -- LSP can handle the formatting for us
            default_format_opts = { lsp_format = "fallback" },
            format_on_save = function(bufnr)
                -- Disable for Go files since go.nvim handles it
                if vim.bo[bufnr].filetype == "go" then
                    return
                end
                return { timeout_ms = 500, async = false }
            end,
        })
    end,
}
