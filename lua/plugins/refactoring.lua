-- Treesitter-based refactors (extract function/variable, inline) for Python, TS, Lua, Go, ...
-- Needs Neovim >= 0.12.5. Keymaps are operators: use them on a visual selection,
-- or in normal mode followed by a motion (e.g. <leader>reip = extract paragraph).
return {
    "ThePrimeagen/refactoring.nvim",
    dependencies = {
        -- only needed on Neovim 0.12; drop once on 0.13
        "lewis6991/async.nvim",
    },
    lazy = false,
    config = function()
        local refactoring = require("refactoring")
        local map = vim.keymap.set

        map({ "n", "x" }, "<leader>re", function()
            return refactoring.extract_func()
        end, { expr = true, desc = "Extract function" })
        map("n", "<leader>ree", function()
            return refactoring.extract_func() .. "_"
        end, { expr = true, desc = "Extract function (current line)" })

        map({ "n", "x" }, "<leader>rv", function()
            return refactoring.extract_var()
        end, { expr = true, desc = "Extract variable" })
        map("n", "<leader>rvv", function()
            return refactoring.extract_var() .. "_"
        end, { expr = true, desc = "Extract variable (current line)" })

        map({ "n", "x" }, "<leader>ri", function()
            return refactoring.inline_var()
        end, { expr = true, desc = "Inline variable" })
        map({ "n", "x" }, "<leader>rI", function()
            return refactoring.inline_func()
        end, { expr = true, desc = "Inline function" })
    end,
}
