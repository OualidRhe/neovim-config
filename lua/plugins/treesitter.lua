-- Treesitter for better syntax highlighting
return {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = false,
    priority = 900,
    -- mason puts tree-sitter-cli on PATH, which parser installs need
    dependencies = { "williamboman/mason.nvim" },
    config = function()
        require("nvim-treesitter").setup()

        -- Installs missing parsers in the background; no-op once installed
        require("nvim-treesitter").install({
            "python",
            "toml",
            "bash",
            "json",
            "yaml",
            "javascript",
            "typescript",
            "tsx",
            "java",
        })

        -- Enable treesitter highlighting automatically
        vim.api.nvim_create_autocmd("FileType", {
            callback = function(args)
                pcall(vim.treesitter.start, args.buf)
            end,
        })
    end,
}
