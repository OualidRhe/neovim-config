-- LSP Configuration for Neovim 0.11+
return {
    {
        "williamboman/mason.nvim",
        lazy = false,
        config = function()
            require("mason").setup()
        end,
    },
    {
        "williamboman/mason-lspconfig.nvim",
        lazy = false,
        dependencies = { "williamboman/mason.nvim" },
        config = function()
            require("mason-lspconfig").setup({
                -- servers are enabled explicitly in lua/lsp.lua (jdtls via nvim-jdtls)
                automatic_enable = false,
                ensure_installed = {
                    "clangd",
                    "ts_ls",
                    "jdtls",
                    "lua_ls",
                    "bashls",
                    "basedpyright",
                    "prismals",
                },
            })
        end,
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        lazy = false,
        dependencies = { "williamboman/mason.nvim" },
        config = function()
            require("mason-tool-installer").setup({
                ensure_installed = {
                    "java-debug-adapter",
                    "java-test",
                    "prettierd",
                    "ruff",
                    "debugpy",
                    "tree-sitter-cli",
                    "sql-formatter",
                },
            })
        end,
    },
    {
        "j-hui/fidget.nvim",
        event = "LspAttach",
        opts = {},
    },
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {},
    },
}
